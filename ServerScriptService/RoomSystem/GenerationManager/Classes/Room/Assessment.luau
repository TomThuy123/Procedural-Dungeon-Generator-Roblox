--// Services
local RP = game:GetService("ReplicatedStorage")

--// ItemData
local RoomFolder = RP:WaitForChild("Models").RoomModels

--// Modules
local Placement = require(script.Parent.Placement)
local RoomCustoms = require(script.Parent.RoomCustoms)
local MapCustoms = require(script.Parent.MapCustoms)

--// Types
local RoomTypes = require(script.Parent.CustomTypes)

type RoomData = RoomTypes.RoomData
type RoomState = RoomTypes.RoomState

local Assessment = {}

--// Assessment Functions

function Assessment:AssessCurrRoom(): Model?
	--// Room and Door Info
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
		local ConnRoom = self:AssessCurrDoorway(CurrData)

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
	local CurrFreeDoorwayIDs = CurrData.FreeDoorway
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

		--// Register Curr/Conn Rooms
		self:RegisterRoom(CurrData, CurrDoorway, ConnRoom, ConnDoorway)	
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

	local ConnRoomIDs = {}
	for RoomType in pairs(CompatibleRooms) do
		table.insert(ConnRoomIDs, RoomType)
	end
	table.sort(ConnRoomIDs)

	while #ConnRoomIDs > 0 do
		--// Seeded Selection
		local RandomIndex: number = self.RNG:NextInteger(1, #ConnRoomIDs)
		local SelectedID: string = ConnRoomIDs[RandomIndex]
		local CandidateConnRoom: Model = RoomFolder[self.Map]["ConnectivePlaces"][SelectedID]:Clone()

		--// Assess ConnDoorway
		local ConnDoorway = self:AssessConnDoorway(CurrData, CurrDoorway, CandidateConnRoom)

		--// Validate ConnDoorway
		if ConnDoorway then
			return CandidateConnRoom, ConnDoorway
		end

		CandidateConnRoom:Destroy()
		table.remove(ConnRoomIDs, RandomIndex)
	end

	return nil, nil
end

function Assessment:AssessConnDoorway(CurrData: RoomData, CurrDoorway: Model, ConnRoom: Model): Model?
	--// Room and Door Info
	local CurrDoorType: string = CurrDoorway:GetAttribute("Type")
	local ConnRoomName: string = ConnRoom.Name
	local ConnDoorwayIDs = table.clone(self.DoorwayDatabase[CurrDoorType][ConnRoomName])
	table.sort(ConnDoorwayIDs)

	while #ConnDoorwayIDs > 0 do
		--// Seeded Selection
		local RandomIndex: number = self.RNG:NextInteger(1, #ConnDoorwayIDs)
		local SelectedID: string = ConnDoorwayIDs[RandomIndex]
		table.remove(ConnDoorwayIDs, RandomIndex)
		
		local ConnDoorway: Model = ConnRoom.Doorway[SelectedID]

		--// Direction Compatibility Check
		local CurrToConnCheck = self:CheckDirectionCompatibility(CurrDoorway, ConnDoorway)
		local ConnToCurrCheck = self:CheckDirectionCompatibility(ConnDoorway, CurrDoorway)
		if not CurrToConnCheck or not ConnToCurrCheck then continue end
		
		--// New Room Positioning
		Placement.AlignRoom(CurrDoorway, ConnRoom, ConnDoorway)
		
		--// Additional Checks
		local Context = {
			CurrData = CurrData,
			ConnDoorway = ConnDoorway,
			ConnRoom = ConnRoom,
			Map = self.Map,
			Config = self.Config,
			RoomObject = self,
		}
		if not RoomCustoms.CheckCustom(Context) or not MapCustoms.CheckCustom(Context) or Placement.CheckCollision(ConnRoom) then continue end

		return ConnDoorway
	end

	return nil
end

return Assessment
