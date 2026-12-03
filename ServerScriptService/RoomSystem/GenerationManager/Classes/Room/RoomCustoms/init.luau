--// Services
local RP = game:GetService("ReplicatedStorage")

--// ItemData
local MapFolder = RP:WaitForChild("Modules").ItemData.Map


local RoomCustoms = {}

function RoomCustoms.CheckCustom(Context): boolean?
	local CurrData = Context.CurrData
	local ConnDoorway = Context.ConnDoorway
	local ConnRoom = Context.ConnRoom
	local Map = Context.Map	
	local Config = Context.Config
	
	if not Config.RoomWithCustom then return true end
	if not Config.RoomWithCustom[Context.ConnRoom.Name] then return true end
	
	for CustomName, Info in Config.RoomWithCustom[ConnRoom.Name] do
		if not script:FindFirstChild(CustomName) then continue end
		
		local CustomChecker = require(script[CustomName])
		local Result = CustomChecker.Check(Context, Info)
		
		if Result == false then return false end
	end
	
	return true
end

return RoomCustoms
