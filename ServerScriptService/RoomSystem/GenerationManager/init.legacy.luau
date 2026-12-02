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


--// Functions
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
	
	return self
end

function GenerationSystem:StartSession(Data)
	local CurrentSession = self.Session
	
	------- || Validation || -------
	if CurrentSession.Ongoing then return end
	if typeof(Data) ~= "table" then return end
	if typeof(Data.Map) ~= "string" then return end
	if typeof(Data.Seed) ~="number" then return end
	------- || Validation || -------
	
	
	--// Initialize Map
	local MapName: string = Data.Map
	if not MapFolder:FindFirstChild(Data.Map) then MapName = "Template" end
	
	local Config = require(MapFolder[MapName])
	
	--// Initialize CurrentSession
	CurrentSession.Room = Room.new(Data.Seed)
	CurrentSession.Room:InitDoorwayData(MapName)
	
	local StartRoom: Model = CurrentSession.Room:GenerateStartRoom(MapName, self.GenerationPlot)
	
	CurrentSession.Config = Config
	CurrentSession.CurrentMap = MapName
	CurrentSession.Ongoing = true
	
end

function GenerationSystem:EndSession()
	local CurrentSession = self.Session
	
	if not CurrentSession.Ongoing then return end
	CurrentSession.Ongoing = false
	CurrentSession.CurrentMap = ""
	CurrentSession.Config = nil
	CurrentSession.Room = {}
	
	for i,v in pairs(self.GenerationPlot.Models:GetChildren()) do
		v:Destroy()
	end
end

local System = GenerationSystem.new()

function GenerationSystem:Generate(Data)
	local CurrentSession = self.Session
	
	------- || Validation || -------
	if not CurrentSession.Ongoing then return end
	if typeof(Data) ~= "table" then return end
	if not Data.RequiredRoomCnt then return end
	if typeof(Data.RequiredRoomCnt) ~= "number" then return end
	------- || Validation || -------
	
	local RequiredRoomCount = Data.RequiredRoomCnt
	
	while CurrentSession.Room.NextRoomID - 1 < RequiredRoomCount do
		local GeneratedRoom = CurrentSession.Room:GenerateRoom(CurrentSession.CurrentMap,self.GenerationPlot)

		if not GeneratedRoom then warn("Unable to generate more room") break end
		task.wait()
	end
end


--// Generation Attempt
System:StartSession({Map = "Template", Seed = 1234})
System:Generate({RequiredRoomCnt = 4000})




