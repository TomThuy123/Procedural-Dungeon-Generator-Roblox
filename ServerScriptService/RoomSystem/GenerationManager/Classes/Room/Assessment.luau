--// Services
local RP = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

--// ItemData
local RoomFolder = ServerStorage:WaitForChild("Models").RoomModels

--// Modules
local Placement = require(script.Parent.Placement)
local RoomCustoms = require(script.Parent.RoomCustoms)
local MapCustoms = require(script.Parent.MapCustoms)

--// Types
local RoomTypes = require(script.Parent.CustomTypes)

type RoomData = RoomTypes.RoomData
type ContextType = RoomTypes.ContextType

local Assessment = {}

--// Assessment Functions

function Assessment:AssessCurrRoom(): Model?
	--// Building sorted array for seeded selection 
	local FreeRoomIDs = {}
	for RoomID in pairs(self.StateStorage.Free) do
		table.insert(FreeRoomIDs, RoomID)
	end
	table.sort(FreeRoomIDs)
	
	while #FreeRoomIDs > 0 do
		--// Seeded Selection
		local RandomIndex: number = self.RNG:NextInteger(1, #FreeRoomIDs)
		local SelectedID: number = FreeRoomIDs[RandomIndex]
		local CurrData: RoomData = self.StateStorage.Free[SelectedID]

		--// Assess CurrDoorway
		local ConnRoom: Model? = self:AssessCurrDoorway(CurrData)

		--// Validate CurrDoorway
		if ConnRoom then
			return ConnRoom
		end
		table.remove(FreeRoomIDs, RandomIndex)
	end

	return nil
end

function Assessment:AssessCurrDoorway(CurrData: RoomData): Model?	
	--// Room and Door Info
	local ConnRoom: Model?, ConnDoorway: Model?
	local CurrFreeDoorwayIDs = CurrData.FreeDoorway --// Its actually the Data's actual table, intentionally changed yes.
	table.sort(CurrFreeDoorwayIDs)

	while #CurrFreeDoorwayIDs > 0  do
		--// Seeded Selection
		local RandomIndex: number = self.RNG:NextInteger(1, #CurrFreeDoorwayIDs)
		local SelectedID: string = CurrFreeDoorwayIDs[RandomIndex]
		local CurrDoorway: Model = CurrData.Model.Doorway[SelectedID]	

		--// Assess ConnRoom
		ConnRoom, ConnDoorway = self:AssessConnRoom(CurrData, CurrDoorway)
		table.remove(CurrFreeDoorwayIDs, RandomIndex)

		--// Validate ConnRoom
		if not ConnRoom or not ConnDoorway then
			continue
		end

		--// Connect and Register Curr/Conn Rooms
		self:ConnectRoom(CurrData, CurrDoorway, ConnRoom, ConnDoorway)	
		break
	end

	--// Update CurrRoom state
	self:UpdateRoomState(CurrData)
	return ConnRoom
end

function Assessment:AssessConnRoom(CurrData: RoomData, CurrDoorway: Model): (Model?, Model?)	
	--// Room and Door Info
	local CurrDoorType: string = CurrDoorway:GetAttribute("Type")
	local CompatibleRooms = self.DoorwayDatabase[CurrDoorType]
	if not CompatibleRooms then return nil, nil end
	
	--// Building sorted array for seeded selection 
	local ConnRoomNames = {}
	for RoomType in pairs(CompatibleRooms) do
		table.insert(ConnRoomNames, RoomType)
	end
	table.sort(ConnRoomNames)

	while #ConnRoomNames > 0 do
		--// Seeded Selection
		local RandomIndex: number = self.RNG:NextInteger(1, #ConnRoomNames)
		local SelectedName: string = ConnRoomNames[RandomIndex]
		local CandidateConnRoom: Model = RoomFolder[self.Map]["ConnectivePlaces"][SelectedName]
		local ConnProxy: Model = self.ProxyStorage[SelectedName]

		--// Assess ConnDoorway
		local ConnDoorway: Model? = self:AssessConnDoorway(CurrData, CurrDoorway, CandidateConnRoom)

		--// Validate ConnDoorway
		if ConnDoorway then
			local ConnRoom: Model = CandidateConnRoom:Clone()
			ConnRoom:PivotTo(ConnProxy:GetPivot())
			return ConnRoom, ConnRoom.Doorway[ConnDoorway.Name]
		end

		table.remove(ConnRoomNames, RandomIndex)
	end

	return nil, nil
end

function Assessment:AssessConnDoorway(CurrData: RoomData, CurrDoorway: Model, ConnRoom: Model): Model?
	--// Room and Door Info
	local CurrDoorType: string = CurrDoorway:GetAttribute("Type")
	local ConnRoomName: string = ConnRoom.Name
	local ConnProxy: Model = self.ProxyStorage[ConnRoomName]
	local ConnDoorwayIDs = table.clone(self.DoorwayDatabase[CurrDoorType][ConnRoomName])
	table.sort(ConnDoorwayIDs)

	while #ConnDoorwayIDs > 0 do
		--// Seeded Selection
		local RandomIndex: number = self.RNG:NextInteger(1, #ConnDoorwayIDs)
		local SelectedID: string = ConnDoorwayIDs[RandomIndex]
		table.remove(ConnDoorwayIDs, RandomIndex)
		
		local ConnDoorway: Model = ConnRoom.Doorway[SelectedID]

		--// Direction Compatibility Check
		local CurrToConnCheck = Placement.CheckDirectionCompatibility(CurrDoorway, ConnDoorway)
		local ConnToCurrCheck = Placement.CheckDirectionCompatibility(ConnDoorway, CurrDoorway)
		if not CurrToConnCheck or not ConnToCurrCheck then continue end
		
		--// New Room Positioning
		Placement.AlignRoom(CurrDoorway, ConnRoom, ConnDoorway, ConnProxy) 
		
		--// Additional Checks
		local Context: ContextType = {
			CurrData = CurrData,
			ConnDoorway = ConnDoorway,
			ConnRoom = ConnRoom,
			Map = self.Map,
			Config = self.Config,
			RoomObject = self,
			ConnProxy = ConnProxy
		}
		if not RoomCustoms.CheckCustom(Context) or not MapCustoms.CheckCustom(Context) or Placement.CheckCollision(ConnProxy) then continue end

		return ConnDoorway
	end

	return nil
end

return Assessment
