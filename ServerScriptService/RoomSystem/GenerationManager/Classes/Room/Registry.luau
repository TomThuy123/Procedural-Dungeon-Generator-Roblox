--// Services
local RP = game:GetService("ReplicatedStorage")

--// ItemData
local RoomFolder = RP:WaitForChild("Models").RoomModels

--// Infos
local DoorwayDefaults = {
	Connected = false;
	State = "Exit";
	Type = "A1";
	DirectionType = "Sideway";
	CompatibleDirections = "Any"
	
}

--// Types
local RoomTypes = require(script.Parent.CustomTypes)

type RoomData = RoomTypes.RoomData
type RoomState = RoomTypes.RoomState

local Registry = {}

--// Room Data Functions

function Registry:SetRoomState(Data: RoomData, NewState: RoomState)
	self.StateStorage[Data.State][Data.RoomID] = nil
	Data.State = NewState
	self.StateStorage[NewState][Data.RoomID] = Data
end

function Registry:UpdateRoomState(Data: RoomData)
	if #Data.FreeDoorway > 0 then
		self:SetRoomState(Data, "Free")
		return
	end

	local ParentRoomID = Data.ParentRoom.RoomID

	for RoomID in Data.Neighbours do
		if RoomID ~= ParentRoomID then
			self:SetRoomState(Data, "SoftDeadEnd")
			return
		end
	end

	self:SetRoomState(Data, "HardDeadEnd")
end

function Registry:ConnectRoom(ParentData: RoomData, CurrDoorway: Model, ConnRoom: Model, ConnDoor: Model)
	local ConnData = self:CreateRoomData(ConnRoom, self.NextRoomID, ConnDoor)
	
	--// Establish Parent
	ConnData.ParentRoom = {
		RoomID = ParentData.RoomID;
		DoorwayIdChild = ConnDoor.Name;
		DoorwayIdParent = CurrDoorway.Name;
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
	
	--// Establish Doorway States
	CurrDoorway:SetAttribute("Connected", true)
	ConnDoor:SetAttribute("Connected", true)
	ConnDoor:SetAttribute("State", "Entrance")
	
	--// Register Room Data
	self:RegisterRoomData(ConnData)
end

function Registry:CreateRoomData(RoomModel: Model, RoomID: number, Entrance: Model?): RoomData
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
		self:ApplyDoorwayDefault(Doorway)
		if Doorway ~= Entrance then
			table.insert(Data.FreeDoorway, Doorway.Name)
		end
	end

	return Data
end

function Registry:RegisterRoomData(Data: RoomData)
	local RoomID = Data.RoomID
	local RoomType = Data.RoomType

	Data.Model.Name = tostring(RoomID)
	self.RoomData[RoomID] = Data
	self.RoomCount[RoomType] = (self.RoomCount[RoomType] or 0) + 1
	self.NextRoomID += 1
	self:UpdateRoomState(Data)
end

--// Door Data Functions

function Registry:ApplyDoorwayDefault(Doorway: Model)
	assert(Doorway:IsA("Model"), "Expected a doorway Model")
	for Attribute, Value in DoorwayDefaults do
		if Doorway:GetAttribute(Attribute) == nil then
			Doorway:SetAttribute(Attribute, Value)
		end
	end
end

return Registry
