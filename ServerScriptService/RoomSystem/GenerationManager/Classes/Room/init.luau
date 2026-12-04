--// Services
local RP = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

--// ItemData
local RoomFolder = ServerStorage:WaitForChild("Models").RoomModels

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
	assert(CurrentSession, "Room.new requires a session")
	
	return setmetatable({
		RoomData = {};
		StateStorage = {
			Free = {};
			SoftDeadEnd = {}; 
			HardDeadEnd = {};
		}, 
		DoorwayDatabase = {},
		SoftBacktrackCap = CurrentSession.SoftBacktrackCap, 
		SoftBacktrackCounter = 0,
		RNG = Random.new(CurrentSession.SeedRNG:NextInteger(1,2147483467)),
		Config = CurrentSession.Config, 
		Map = CurrentSession.CurrentMap,
		TotalRoomCount = 0;
		RoomCount = {}, 
		NextRoomID = 1,	
	}, Room)
end

function Room:InitDoorwayData()
	local Map: string = self.Map
	local ConnectivePlaces: Folder = RoomFolder[Map]:WaitForChild("ConnectivePlaces")
	
	self.DoorwayDatabase = {}
	local Database = self.DoorwayDatabase
	
	for _, RoomModel: Model in ConnectivePlaces:GetChildren() do
		for _, Door: Model in RoomModel.Doorway:GetChildren() do
			--// Validate Doorway Attributes
			self:ApplyDoorwayDefault(Door)
			
			--// Assign Doorway types to database
			local DoorType: string = Door:GetAttribute("Type")
			if not Database[DoorType] then Database[DoorType] = {} end
			if not Database[DoorType][RoomModel.Name] then Database[DoorType][RoomModel.Name] = {} end

			table.insert(Database[DoorType][RoomModel.Name], Door.Name)
		end
	end
end

--// Generation Functions

function Room:GenerateStartRoom(GenerationPlot: Folder): Model
	local Map: string = self.Map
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
	local Data: RoomData = self:CreateRoomData(RoomModel, self.NextRoomID, nil)
	self:RegisterRoomData(Data)

	return RoomModel
end

function Room:GenerateRoom(GenerationPlot: Folder): Model?
	local Models: Folder = GenerationPlot.Models
	local GeneratedRoom: Model? = self:AssessCurrRoom()
	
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
