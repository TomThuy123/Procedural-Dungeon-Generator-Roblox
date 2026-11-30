--// Services
local RP = game:GetService("ReplicatedStorage")

--// ItemData
local RoomFolder = RP:WaitForChild("Models").RoomModels

local Room = {}

Room.__index = Room

function Room.new()
	local self = setmetatable({}, Room)
	
	self.RoomData = {}
	self.DoorwayDatabase = {}
	self.RoomCounter = 1
	
	return self
end

function Room:Destroy()
	
	self.RoomData = {}
	self.DoorwayDatabase = {}
	self.RoomCounter = 1
	
end

function Room:InitDoorwayData(Map: string)
	local ConnectivePlaces: Folder = RoomFolder[Map]:WaitForChild("ConnectivePlaces")
	
	local Database = self.DoorwayDatabase
	
	for _, RoomModel: Model in ConnectivePlaces:GetChildren() do
		for _, Door: Model in RoomModel.Doorway:GetChildren() do
			local DoorType = Door:GetAttribute("Type")
			if not Database[DoorType] then Database[DoorType] = {} end
			if not Database[DoorType][RoomModel.Name] then Database[DoorType][RoomModel.Name] = {} end

			table.insert(Database[DoorType][RoomModel.Name], Door.Name)
		end
	end
end

function Room:GenerateRoom()
	
end

function Room:GenerateStartRoom(Map: string, GenerationPlot: Folder): Model
	local StartingPlaces: Folder = RoomFolder[Map]:WaitForChild("StartingPlaces")
	local RandomIndex: number = math.random(1,#StartingPlaces:GetChildren())
	local RoomModel: Model = StartingPlaces:GetChildren()[RandomIndex]:Clone()
	RoomModel.Parent = GenerationPlot.Models
	
	RoomModel:PivotTo(GenerationPlot.StartPoint.CFrame)
	
	local Data = {
		RoomType = RoomModel.Name;
		RoomID = self.RoomCounter;
		Model = RoomModel;
		Connections = {};
		Neighbours = {};
		ParentRoom = {};
		State = "Free"
	}
	
	RoomModel.Name = tostring(Data.RoomID)
	
	self.RoomData[self.RoomCounter] = Data
	self.RoomCounter += 1
	
	return RoomModel
end

return Room
