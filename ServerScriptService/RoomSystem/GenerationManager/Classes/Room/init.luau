--// Services
local RP = game:GetService("ReplicatedStorage")

--// ItemData
local RoomFolder = RP:WaitForChild("Models").RoomModels

--// Class
local Room = {}

Room.__index = Room

--// Modules
local Assessment = require(script.Assessment)
local Registry = require(script.Registry)
local Backtrack = require(script.Backtrack)

--// Types
local RoomTypes = require(script.CustomTypes)

type RoomData = RoomTypes.RoomData
type RoomState = RoomTypes.RoomState

--// Class Main Functions

function Room.new(Seed: number, SoftBacktrackCap: number)
	local self = setmetatable({}, Room)

	self.RoomData = {} :: {[number]: RoomData}
	self.DoorwayDatabase = {}
	self.StateStorage = {
		Free = {} :: {[number]: RoomData};
		SoftDeadEnd = {} :: {[number]: RoomData};
		HardDeadEnd = {} :: {[number]: RoomData};
	} 
	self.NextRoomID = 1
	self.RNG = Random.new(Seed)
	self.SoftBacktrackCap = SoftBacktrackCap
	self.SoftBacktrackCounter = 0
	
	return self
end

function Room:InitDoorwayData(Map: string)
	local ConnectivePlaces: Folder = RoomFolder[Map]:WaitForChild("ConnectivePlaces")
	
	self.DoorwayDatabase = {}
	local Database = self.DoorwayDatabase
	
	for _, RoomModel: Model in ConnectivePlaces:GetChildren() do
		for _, Door: Model in RoomModel.Doorway:GetChildren() do
			--// Validate Doorway Attributes
			self:ApplyDoorwayDefault(Door)
			
			--// Assign Doorway types to database
			local DoorType = Door:GetAttribute("Type")
			if not Database[DoorType] then Database[DoorType] = {} end
			if not Database[DoorType][RoomModel.Name] then Database[DoorType][RoomModel.Name] = {} end

			table.insert(Database[DoorType][RoomModel.Name], Door.Name)
		end
	end
end

--// Generation Functions

function Room:GenerateStartRoom(Map: string, GenerationPlot: Folder): Model?
	local StartingPlaces: Folder = RoomFolder[Map]:WaitForChild("StartingPlaces")

	--// Room Info
	local StartingRooms = StartingPlaces:GetChildren()
	table.sort(StartingRooms, function(A, B)
		return A.Name < B.Name
	end)
	
	--// Seeded Selection
	local RandomIndex: number = self.RNG:NextInteger(1, #StartingRooms)
	local RoomModel: Model = StartingRooms[RandomIndex]:Clone()
	RoomModel.Parent = GenerationPlot.Models

	RoomModel:PivotTo(GenerationPlot.StartPoint.CFrame)
	
	--// Initialize Doorway Dictionary
	local Data = self:CreateRoomData(RoomModel, self.NextRoomID, nil)

	--// Register Room Data
	RoomModel.Name = tostring(Data.RoomID)
	self.RoomData[self.NextRoomID] = Data
	self.StateStorage.Free[self.NextRoomID] = Data
	self.NextRoomID += 1

	return RoomModel
end

function Room:GenerateRoom(Map: string, GenerationPlot: Folder): Model?
	local Models = GenerationPlot.Models
	local GeneratedRoom = self:AssessCurrRoom(Map)

	if not GeneratedRoom then 
		warn("Hard Dead End reached, attempting backtrack")
		GeneratedRoom = self:Backtrack(Map)
		if not GeneratedRoom then 
			warn("Can't backtrack, ending soft generation")
			return nil 
		end
	end

	GeneratedRoom.Parent = Models

	return GeneratedRoom
end

--// Backtrack Functions

function Room:Backtrack(Map: string): Model?
	--// Backtrack loop
	while self.SoftBacktrackCounter < self.SoftBacktrackCap do
		if not self:DeleteRoom() then return nil end
		self.SoftBacktrackCounter += 1
		
		--// Generate New Room
		local ConnRoom = self:AssessCurrRoom(Map)
		
		if ConnRoom then return ConnRoom end
	end
	
	return nil
end

Room.DeleteRoom = Backtrack.DeleteRoom

--// Candidate Assessment Functions

Room.AssessCurrRoom = Assessment.AssessCurrRoom
Room.AssessCurrDoorway = Assessment.AssessCurrDoorway
Room.AssessConnRoom = Assessment.AssessConnRoom
Room.AssessConnDoorway = Assessment.AssessConnDoorway

--// Helper Functions

Room.SetRoomState = Registry.SetRoomState
Room.RegisterRoom = Registry.RegisterRoom
Room.CreateRoomData = Registry.CreateRoomData
Room.ApplyDoorwayDefault = Registry.ApplyDoorwayDefault
Room.SplitCompatibleDirections = Registry.SplitCompatibleDirections
Room.CheckDirectionCompatibility = Registry.CheckDirectionCompatibility

return Room
