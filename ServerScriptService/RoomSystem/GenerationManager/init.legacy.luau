--// Services
local RP = game:GetService("ReplicatedStorage")

--// ItemData
local MapFolder = RP:WaitForChild("Modules").ItemData.Map

--// Classes
local ClassLibrary = script:WaitForChild("Classes")

local GenerationSystem = {}
GenerationSystem.__index = GenerationSystem

local Session = {}
Session.__index = Session

local Room = require(ClassLibrary:WaitForChild("Room"))

--// Helper Functions

--// Registry Functions
function GenerationSystem.new()
	local self = setmetatable({}, GenerationSystem)
	self.Session = Session.new()
	self.GenerationPlot = workspace:WaitForChild("GenerationPlot")
	
	return self
end

function Session.new()
	local self = setmetatable({}, Session)
	
	self.Ongoing = false
	self.CurrentMap = ""
	self.Config = nil
	self.Room = {}
	self.SeedRNG = 0
	self.GenerationCap = 0
	self.GenerationCounter = 0
	self.SoftBacktrackCap = 0;
	
	return self
end

function GenerationSystem:EndSession()
	local CurrentSession = self.Session

	if not CurrentSession.Ongoing then return end
	CurrentSession.Ongoing = false
	CurrentSession.CurrentMap = ""
	CurrentSession.Config = nil
	CurrentSession.Room = {}
	CurrentSession.SeedRNG = 0
	CurrentSession.GenerationCap = 0
	CurrentSession.GenerationCounter = 0
	CurrentSession.SoftBacktrackCap = 0;

	for i,v in pairs(self.GenerationPlot.Models:GetChildren()) do
		v:Destroy()
	end
end

function GenerationSystem:StartSession(Data)
	local CurrentSession = self.Session
	
	------- || Validation || -------
	if CurrentSession.Ongoing then return end
	if typeof(Data) ~= "table" then return end
	if typeof(Data.Map) ~= "string" then return end
	if typeof(Data.Seed) ~="number" then return end
	if typeof(Data.SoftBacktrackCap) ~= "number" then return end
	if typeof(Data.GenerationCap) ~= "number" then return end
	------- || Validation || -------
	
	
	--// Initialize Map
	local MapName: string = Data.Map
	if not MapFolder:FindFirstChild(Data.Map) then MapName = "Template" end
	
	--// Initialize CurrentSession
	CurrentSession.OriginalSeed = Random.new(Data.Seed)
	CurrentSession.Config = require(MapFolder[MapName])
	CurrentSession.CurrentMap = MapName
	CurrentSession.Ongoing = true
	CurrentSession.GenerationCap = Data.GenerationCap
	CurrentSession.GenerationCounter = 0
	CurrentSession.SoftBacktrackCap = Data.SoftBacktrackCap
	CurrentSession.SeedRNG = Random.new(Data.Seed)
	
	--// Initialize Room
	CurrentSession.Room = Room.new(CurrentSession.SeedRNG:NextInteger(1,2147483467), CurrentSession.SoftBacktrackCap)
	CurrentSession.Room:InitDoorwayData(MapName)

	--// Create Start Room
	local StartRoom: Model = CurrentSession.Room:GenerateStartRoom(MapName, self.GenerationPlot)
	
end

--// Generation Functions
function GenerationSystem:Generate(Data)
	local CurrentSession = self.Session
	
	------- || Validation || -------
	if not CurrentSession.Ongoing then return end
	if typeof(Data) ~= "table" then return end
	if not Data.RequiredRoomCnt then return end
	if typeof(Data.RequiredRoomCnt) ~= "number" then return end
	------- || Validation || -------
	
	local RequiredRoomCount = Data.RequiredRoomCnt
	
	while #self.GenerationPlot.Models:GetChildren() < RequiredRoomCount do
		--// Attempt generating room
		local GeneratedRoom = CurrentSession.Room:GenerateRoom(CurrentSession.CurrentMap,self.GenerationPlot)
		
		--// Backtrack's soft cap reached, using new seed
		if not GeneratedRoom then warn("Seed failed, attempting new Seed!") 
			task.spawn(function()
				--// Generation Cap reached, ending seed usage.
				if CurrentSession.GenerationCounter >= CurrentSession.GenerationCap then
					warn("This seed is invalid, please try another one.")
					self:EndSession()
					return
				end
				CurrentSession.GenerationCounter += 1
				self:NewSeed()
				self:Generate(Data)
			end)
			break 
		end
		task.wait()
	end
end

function GenerationSystem:NewSeed()
	local CurrentSession = self.Session

	--// Seeded Selection
	local NextSeed = CurrentSession.SeedRNG:NextInteger(1,2147483467)
	CurrentSession.Room = Room.new(NextSeed, CurrentSession.SoftBacktrackCap)
	CurrentSession.Room:InitDoorwayData(CurrentSession.CurrentMap)
	
	--// Model Deletion
	for _, Model: Model in pairs(self.GenerationPlot.Models:GetChildren()) do
		Model:Destroy()
	end

	--// Create Start Room
	local StartRoom: Model = CurrentSession.Room:GenerateStartRoom(CurrentSession.CurrentMap, self.GenerationPlot)
end

--// Generation Attempt
local System = GenerationSystem.new()
System:StartSession({Map = "Template", Seed = 1234, SoftBacktrackCap = 10, GenerationCap = 10})
System:Generate({RequiredRoomCnt = 4000})




