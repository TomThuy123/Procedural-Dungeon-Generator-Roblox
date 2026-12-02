--// Services
local RP = game:GetService("ReplicatedStorage")

--// ItemData
local RoomFolder = RP:WaitForChild("Models").RoomModels

--// Modules
local Placement = require(script.Parent.Placement)

--// Types
local RoomTypes = require(script.Parent.CustomTypes)

type RoomData = RoomTypes.RoomData
type RoomState = RoomTypes.RoomState

local Assessment = {}

--// Assessment Functions

function Assessment:AssessCurrRoom(Map: string): Model?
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
		local ConnRoom = self:AssessCurrDoorway(CurrData, Map)

		--// Validate CurrDoorway
		if ConnRoom then
			return ConnRoom
		end
		table.remove(FreeRoomIDs, RandomIndex)
	end

	return nil
end

function Assessment:AssessCurrDoorway(CurrData: RoomData, Map: string): Model?	
	--// Room and Door Info
	local ConnRoom: Model?, ConnDoorway: Model?
	local CurrFreeDoorwayIDs = CurrData.FreeDoorway
	table.sort(CurrFreeDoorwayIDs)

	while #CurrFreeDoorwayIDs > 0  do
		--// Seeded Selection
		local RandomIndex: number = self.RNG:NextInteger(1, #CurrFreeDoorwayIDs)
		local SelectedID: string = CurrFreeDoorwayIDs[RandomIndex]
		local CurrDoorway = CurrData.Model.Doorway[SelectedID]	

		--// Assess ConnRoom
		ConnRoom, ConnDoorway = self:AssessConnRoom(CurrDoorway, Map)
		table.remove(CurrFreeDoorwayIDs, RandomIndex)

		--// Validate ConnRoom
		if not ConnRoom or not ConnDoorway then
			continue
		end

		--// Register Curr/Conn Rooms
		CurrDoorway:SetAttribute("Connected", true)
		ConnDoorway:SetAttribute("Connected", true)
		ConnDoorway:SetAttribute("State", "Entrance")
		self:RegisterRoom(CurrData, CurrDoorway, ConnRoom, ConnDoorway)	

		break
	end

	--// Update CurrRoom state
	if #CurrFreeDoorwayIDs == 0 then
		local HasChild = ConnRoom ~= nil

		--//Check if CurrRoom has any children
		for RoomID: number in pairs(CurrData.Neighbours) do
			if RoomID ~= CurrData.ParentRoom.RoomID then
				HasChild = true
				break
			end
		end

		local NewState: RoomState
		if HasChild then NewState = "SoftDeadEnd" else NewState = "HardDeadEnd" end
		self:SetRoomState(CurrData, NewState)
	end

	return ConnRoom
end

function Assessment:AssessConnRoom(CurrDoorway: Model, Map: string): (Model?, Model?)	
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
		local CandidateConnRoom: Model = RoomFolder[Map]["ConnectivePlaces"][SelectedID]:Clone()

		--// Assess ConnDoorway
		local ConnRoom: Model?, ConnDoorway: Model? = self:AssessConnDoorway(CurrDoorway, CandidateConnRoom)

		--// Validate ConnDoorway
		if ConnRoom and ConnDoorway then
			return ConnRoom, ConnDoorway
		end

		CandidateConnRoom:Destroy()
		table.remove(ConnRoomIDs, RandomIndex)
	end

	return nil, nil
end

function Assessment:AssessConnDoorway(CurrDoorway: Model, ConnRoom: Model): (Model?, Model?)	
	--// Room and Door Info
	local CurrDoorType: string = CurrDoorway:GetAttribute("Type")
	local ConnRoomName: string = ConnRoom.Name
	local ConnDoorwayIDs = table.clone(self.DoorwayDatabase[CurrDoorType][ConnRoomName])
	table.sort(ConnDoorwayIDs)

	while #ConnDoorwayIDs > 0 do
		--// Seeded Selection
		local RandomIndex: number = self.RNG:NextInteger(1, #ConnDoorwayIDs)
		local SelectedID: string = ConnDoorwayIDs[RandomIndex]
		local ConnDoorway: Model = ConnRoom.Doorway[SelectedID]

		--// Direction Compatibility Check
		local CurrToConnCheck = self:CheckDirectionCompatibility(CurrDoorway, ConnDoorway)
		local ConnToCurrCheck = self:CheckDirectionCompatibility(ConnDoorway, CurrDoorway)
		if not CurrToConnCheck or not ConnToCurrCheck then
			table.remove(ConnDoorwayIDs, RandomIndex)
			continue
		end
		
		--// New Room Positioning
		Placement.AlignRoom(CurrDoorway, ConnRoom, ConnDoorway)
		
		--// New Room Collision Check
		if Placement.CheckCollision(ConnRoom) then
			table.remove(ConnDoorwayIDs, RandomIndex)
			continue
		end

		return ConnRoom, ConnDoorway
	end

	return nil, nil
end

return Assessment
