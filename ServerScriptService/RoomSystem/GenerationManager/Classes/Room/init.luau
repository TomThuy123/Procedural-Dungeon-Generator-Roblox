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

--// Class Main Functions

function Room.new(CurrentSession)
	local self = setmetatable({}, Room)

	self.RoomData = {} :: {[number]: RoomData}
	self.StateStorage = {
		Free = {} :: {[number]: RoomData};
		SoftDeadEnd = {} :: {[number]: RoomData};
		HardDeadEnd = {} :: {[number]: RoomData};
	} 
	self.DoorwayDatabase = {}
	self.SoftBacktrackCap = CurrentSession.SoftBacktrackCap
	self.SoftBacktrackCounter = 0
	self.RNG = Random.new(CurrentSession.SeedRNG:NextInteger(1,2147483467))
	self.Config = CurrentSession.Config
	self.Map = CurrentSession.CurrentMap
	self.RoomCount = {}
	self.NextRoomID = 1
	
	return self
end

function Room:InitDoorwayData()
	local Map = self.Map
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

function Room:GenerateStartRoom(GenerationPlot: Folder): Model
	local Map = self.Map
	local StartingPlaces: Folder = RoomFolder[Map]:WaitForChild("StartingPlaces")

	--// Room Info
	local StartingRooms = StartingPlaces:GetChildren()
	assert(#StartingRooms > 0, `Map "{Map}" has no starting rooms`)
	table.sort(StartingRooms, function(A, B) return A.Name < B.Name end)
	
	--// Seeded Selection
	local RandomIndex: number = self.RNG:NextInteger(1, #StartingRooms)
	local RoomModel: Model = StartingRooms[RandomIndex]:Clone()
	RoomModel.Parent = GenerationPlot.Models

	RoomModel:PivotTo(GenerationPlot.StartPoint.CFrame)
	
	--// Initialize and registering room data
	local Data = self:CreateRoomData(RoomModel, self.NextRoomID, nil)
	self:RegisterRoomData(Data)

	return RoomModel
end

function Room:GenerateRoom(GenerationPlot: Folder): Model?
	local Models = GenerationPlot.Models
	local GeneratedRoom = self:AssessCurrRoom()
	
	if not GeneratedRoom then 
		GeneratedRoom = self:Backtrack()
		if not GeneratedRoom then 
			warn("Can't backtrack, ending soft generation")
			return nil 
		end
	end

	GeneratedRoom.Parent = Models

	return GeneratedRoom
end

--// Backtrack Functions

Room.Backtrack = Backtrack.Backtrack
Room.DeleteRoom = Backtrack.DeleteRoom

--// Candidate Assessment Functions

Room.AssessCurrRoom = Assessment.AssessCurrRoom
Room.AssessCurrDoorway = Assessment.AssessCurrDoorway
Room.AssessConnRoom = Assessment.AssessConnRoom
Room.AssessConnDoorway = Assessment.AssessConnDoorway

--// Registry Functions

Room.SetRoomState = Registry.SetRoomState
Room.UpdateRoomState = Registry.UpdateRoomState
Room.ConnectRoom = Registry.ConnectRoom
Room.CreateRoomData = Registry.CreateRoomData
Room.RegisterRoomData = Registry.RegisterRoomData
Room.ApplyDoorwayDefault = Registry.ApplyDoorwayDefault

return Room
