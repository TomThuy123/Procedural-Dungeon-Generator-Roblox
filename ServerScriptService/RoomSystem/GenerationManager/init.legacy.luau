--// Services
local RP = game:GetService("ReplicatedStorage")

--// ItemData
local MapFolder = RP:WaitForChild("Modules").ItemData.Map

--// Types
local SessionTypes = require(script.CustomTypes)

type SessionData = SessionTypes.SessionData
type MapConfig = SessionTypes.MapConfig

--// Classes
local ClassLibrary = script:WaitForChild("Classes")

local GenerationSystem = {}
GenerationSystem.__index = GenerationSystem

local Session = {}
Session.__index = Session

local Room = require(ClassLibrary:WaitForChild("Room"))

--// Class Functions
function GenerationSystem.new()
	local self = setmetatable({}, GenerationSystem)
	self.Session = Session.new()
	self.GenerationPlot = workspace:WaitForChild("GenerationPlot")
	
	return self
end

function Session.new(Data: SessionData?, MapName: string?, Config: MapConfig?)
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
		RequiredRoomCnt = Data.RequiredRoomCnt,
	}, Session)
end

--// Session Functions

function GenerationSystem:EndSession()
	if not self.Session.Ongoing then return end

	self.Session.Ongoing = false
	self.Session = Session.new()

	self:ClearModels()
end

function GenerationSystem:StartSession(Data: SessionData)
	-----------|| Validation ||-----------
	if self.Session.Ongoing then return end
	if typeof(Data) ~= "table" then return end
	if typeof(Data.Map) ~= "string" then return end
	if typeof(Data.Seed) ~= "number" then return end
	if typeof(Data.SoftBacktrackCap) ~= "number" then return end
	if typeof(Data.GenerationCap) ~= "number" then return end
	if typeof(Data.RequiredRoomCnt) ~= "number" then return end
	-----------|| Validation ||-----------
	
	--// Establishing Map
	local MapName: string = Data.Map
	if not MapFolder:FindFirstChild(MapName) then MapName = "Template" end

	local Config = require(MapFolder[MapName])
	local CurrentSession = Session.new(Data, MapName, Config)
	self.Session = CurrentSession
	
	--// Establishing Room
	self:BuildAttempt()
end

--// Generation Functions
function GenerationSystem:Generate()
	local CurrentSession = self.Session
	
	------- || Validation || -------
	if not CurrentSession.Ongoing then return end
	------- || Validation || -------
	
	local RequiredRoomCount = CurrentSession.RequiredRoomCnt
	
	--// Time slicing
	local FrameBudget = 1/240 
	local FrameStart = os.clock()
	
	
	local Models = self.GenerationPlot.Models
	
	while #Models:GetChildren() < RequiredRoomCount do
		local GeneratedRoom = CurrentSession.Room:GenerateRoom(self.GenerationPlot)
		
		if os.clock() - FrameStart > FrameBudget then
			task.wait()
			FrameStart = os.clock()
		end
		
		if GeneratedRoom then  continue end

		if CurrentSession.GenerationCounter >= CurrentSession.GenerationCap then
			warn("Generation retry limit reached.")
			self:EndSession()
			return
		end

		warn("Seed failed, attempting a new seed.")
		CurrentSession.GenerationCounter += 1
		self:BuildAttempt()
		task.wait()
		FrameStart = os.clock()
	end
end

--// Helper Functions
function GenerationSystem:ClearModels()
	for _, Model in self.GenerationPlot.Models:GetChildren() do
		Model:Destroy()
	end
end

function GenerationSystem:BuildAttempt()
	local CurrentSession = self.Session

	self:ClearModels()
	CurrentSession.Room = Room.new(CurrentSession)
	CurrentSession.Room:InitDoorwayData()
	CurrentSession.Room:GenerateStartRoom(self.GenerationPlot)
end


--// Generation Attempt
local System = GenerationSystem.new()
System:StartSession({Map = "Template", Seed = 1234, SoftBacktrackCap = 10, GenerationCap = 100, RequiredRoomCnt = 4000})
System:Generate()




