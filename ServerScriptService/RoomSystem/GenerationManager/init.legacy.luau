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

function Session.new(Data, MapName, Config)
	if not Data then
		return setmetatable({ Ongoing = false }, Session)
	end

	return setmetatable({
		Ongoing = true,
		CurrentMap = MapName,
		Config = Config,
		OriginalSeed = Data.Seed,
		SeedRNG = Random.new(Data.Seed),
		GenerationCap = Data.GenerationCap,
		GenerationCounter = 0,
		SoftBacktrackCap = Data.SoftBacktrackCap,
	}, Session)
end

function GenerationSystem:EndSession()
	if not self.Session.Ongoing then return end

	self.Session.Ongoing = false
	self.Session = Session.new()

	for _, Model in self.GenerationPlot.Models:GetChildren() do
		Model:Destroy()
	end
end

function GenerationSystem:StartSession(Data)
	-----------|| Validation ||-----------
	if self.Session.Ongoing then return end
	if typeof(Data) ~= "table" then return end
	if typeof(Data.Map) ~= "string" then return end
	if typeof(Data.Seed) ~= "number" then return end
	if typeof(Data.SoftBacktrackCap) ~= "number" then return end
	if typeof(Data.GenerationCap) ~= "number" then return end
	-----------|| Validation ||-----------
	
	--// Establishing Map
	local MapName: string = Data.Map
	if not MapFolder:FindFirstChild(MapName) then MapName = "Template" end

	local Config = require(MapFolder[MapName])
	local CurrentSession = Session.new(Data, MapName, Config)

	--// Establishing Room
	CurrentSession.Room = Room.new(CurrentSession)
	CurrentSession.Room:InitDoorwayData()
	CurrentSession.Room:GenerateStartRoom(self.GenerationPlot)

	self.Session = CurrentSession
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
	
	local Models = self.GenerationPlot.Models
	
	while #Models:GetChildren() < RequiredRoomCount do
		local GeneratedRoom = CurrentSession.Room:GenerateRoom(self.GenerationPlot)

		if GeneratedRoom then
			task.wait()
			continue
		end

		if CurrentSession.GenerationCounter >= CurrentSession.GenerationCap then
			warn("Generation retry limit reached.")
			self:EndSession()
			return
		end

		warn("Seed failed, attempting a new seed.")
		CurrentSession.GenerationCounter += 1
		self:NewRoom()
		task.wait()
	end
end

function GenerationSystem:NewRoom()
	local CurrentSession = self.Session

	--// New Room
	CurrentSession.Room = Room.new(CurrentSession)
	CurrentSession.Room:InitDoorwayData(CurrentSession.CurrentMap)
	
	--// Model Deletion
	for _, Model: Model in pairs(self.GenerationPlot.Models:GetChildren()) do
		Model:Destroy()
	end

	--// Create Start Room
	local StartRoom: Model = CurrentSession.Room:GenerateStartRoom(self.GenerationPlot)
end

--// Generation Attempt
local System = GenerationSystem.new()
System:StartSession({Map = "Template", Seed = 1234, SoftBacktrackCap = 10, GenerationCap = 10})
System:Generate({RequiredRoomCnt = 4000})




