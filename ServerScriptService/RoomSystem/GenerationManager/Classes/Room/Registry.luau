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

function Registry:RegisterRoom(ParentData: RoomData, CurrDoorway: Model, ConnRoom: Model, ConnDoor: Model)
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
	
	--// Register Room Data
	ConnRoom.Name = tostring(ConnData.RoomID)
	if #ConnData.FreeDoorway == 0 then
		ConnData.State = "HardDeadEnd"
	end
	
	--// Establish Doorway States
	CurrDoorway:SetAttribute("Connected", true)
	ConnDoor:SetAttribute("Connected", true)
	ConnDoor:SetAttribute("State", "Entrance")
	
	self.RoomData[ConnData.RoomID] = ConnData
	local RoomType = ConnData.RoomType
	self.RoomCount[RoomType] = (self.RoomCount[RoomType] or 0) + 1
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
		self:ApplyDoorwayDefault(Doorway)
		Data.Connections[Doorway.Name] = {}
		if Doorway ~= Entrance then
			table.insert(Data.FreeDoorway, Doorway.Name)
		end
	end

	return Data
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

function Registry:SplitCompatibleDirections(CompatibleDirection: string): {[string]: boolean}
	local Directions = {}
	for _, Direction in string.split(CompatibleDirection, ",") do
		if Direction ~= "" then
			Directions[Direction] = true
		end
	end
	return Directions
end

function Registry:CheckDirectionCompatibility(CurrDoorway: Model, ConnDoorway: Model): boolean
	--// Type Validation
	assert(CurrDoorway:IsA("Model"), "Expected a doorway Model")
	assert(ConnDoorway:IsA("Model"), "Expected a doorway Model")
	
	--// Direction Validation
	local CurrCompatibleDirections = CurrDoorway:GetAttribute("CompatibleDirections")
	local ConnDirectionType = ConnDoorway:GetAttribute("DirectionType")
	if CurrCompatibleDirections == "Any" or CurrCompatibleDirections == "" then return true end
	local CurrCompatibleList = self:SplitCompatibleDirections(CurrCompatibleDirections)
	if CurrCompatibleList[ConnDirectionType] then return true end
	return false
end

return Registry
