--// Services
local RP = game:GetService("ReplicatedStorage")

--// Modules
local GenerationSystem = require(script.Parent.GenerationManager)

--// Remote
local Send = RP.Remote.Send
local SessionEnded = RP.Remote.SessionEnded

--// Functions

local function NumberChecker(Value, Min, Max) --// Just to prevent lag, but ye its optional
	return typeof(Value) == "number" and Value % 1 == 0 and Value >= Min and Value <= Max
end

local function WrongInput()
	warn("Invalid input")
	return nil
end

--// Generation
local System = GenerationSystem.new()

Send.OnServerInvoke = function(Player, Data)	
	--// Ending Session
	if System.Session.Ongoing then
		print("Ending Session")
		System:EndSession()
		return false
	end
	
	-----------|| Validation ||-----------
	if typeof(Data) ~= "table" then return WrongInput() end
	if not NumberChecker(Data.BacktrackCap, 0, 1000) then return WrongInput() end
	if not NumberChecker(Data.GenerationCap, 0, 1000) then return WrongInput() end
	if not NumberChecker(Data.RoomTarget, 1, 20000) then return WrongInput() end
	if not NumberChecker(Data.SeedPrompt, -2^31, 2^31 - 1) then return WrongInput() end
	if typeof(Data.MapPrompt) ~= "string" then return WrongInput() end
	-----------|| Validation ||-----------
	
	local BacktrackCap = Data.BacktrackCap 
	local GenerationCap = Data.GenerationCap
	local RoomTarget = Data.RoomTarget
	local SeedPrompt = Data.SeedPrompt
	local MapPrompt = Data.MapPrompt
	
	print("Start Session")
	System:StartSession({
		Map = MapPrompt, 
		Seed = SeedPrompt,
		SoftBacktrackCap = BacktrackCap,
		GenerationCap = GenerationCap,
		RequiredRoomCnt = RoomTarget
	})
	task.spawn(function()
		local StartTime = os.clock()
		System:Generate()
		print(`Generation took {os.clock() - StartTime} seconds`)

		if not System.Session.Ongoing then
			SessionEnded:FireClient(Player)
		end
	end)
	return true
end
