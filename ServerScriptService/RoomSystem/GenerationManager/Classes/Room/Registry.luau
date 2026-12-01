--// Services
local RP = game:GetService("ReplicatedStorage")

--// ItemData
local RoomFolder = RP:WaitForChild("Models").RoomModels

--// Types
local RoomTypes = require(script.Parent.CustomTypes)

type RoomData = RoomTypes.RoomData
type RoomState = RoomTypes.RoomState

local Registry = {}

function Registry:SetRoomState(Data: RoomData, NewState: RoomState)
	self.StateStorage[Data.State][Data.RoomID] = nil
	Data.State = NewState
	self.StateStorage[NewState][Data.RoomID] = Data
end

function Registry:RegisterRoom(ParentData: RoomData, CurrDoorway: Model, ConnRoom: Model, ConnDoor: Model)
	local ConnData = self:CreateRoomData(ConnRoom, self.NextRoomID, ConnDoor)
	
	--// Establish Parent
	ConnData.ParentRoom = {
		RoomID = ParentData.RoomID;
		DoorwayIdCurr = ConnDoor.Name;
		DoorwayIdConn = CurrDoorway.Name;
	}

	--// Establish Connections
	ConnData.Connections[ConnDoor.Name] = {
		RoomID = ParentData.RoomID;
		DoorwayIdConn = CurrDoorway.Name;
	}

	ParentData.Connections[CurrDoorway.Name] = {
		RoomID = ConnData.RoomID;
		DoorwayIdConn = ConnDoor.Name;
	}
	
	--// Establish Neighbours
	ParentData.Neighbours[ConnData.RoomID] = true
	ConnData.Neighbours[ParentData.RoomID] = true
	
	--// Register Room Data
	ConnRoom.Name = tostring(ConnData.RoomID)
	if #ConnData.FreeDoorway == 0 then
		ConnData.State = "HardDeadEnd"
	end
	
	self.RoomData[ConnData.RoomID] = ConnData
	self.StateStorage[ConnData.State][ConnData.RoomID] = ConnData
	self.NextRoomID += 1

end

function Registry:CreateRoomData(RoomModel: Model, RoomID: number, Entrance: Model?)
	local Data: RoomData = {
		RoomType = RoomModel.Name;
		RoomID = RoomID;
		Model = RoomModel;
		Connections = {};
		Neighbours = {};
		ParentRoom = {};
		FreeDoorway = {};
		State = "Free";
	}

	for _, Doorway in RoomModel.Doorway:GetChildren() do
		Data.Connections[Doorway.Name] = {}
		if Doorway ~= Entrance then
			table.insert(Data.FreeDoorway, Doorway.Name)
		end
	end

	return Data
end

return Registry
