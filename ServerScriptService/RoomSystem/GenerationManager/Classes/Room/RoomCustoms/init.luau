--// Types
local RoomTypes = require(script.Parent.CustomTypes)
type ContextType = RoomTypes.ContextType

local RoomCustoms = {}

local Warned = {}

local function Warner(CustomName: string, Message: string)
	if Warned[CustomName] then return end
	Warned[CustomName] = true
	warn(`RoomCustoms: "{CustomName}" {Message}, skipping`)
end

function RoomCustoms.CheckCustom(Context: ContextType): boolean?
	local SelectedRoom = Context.ConnRoom
	local Config = Context.Config

	if not Config.RoomWithCustom then return true end
	if not Config.RoomWithCustom[SelectedRoom.Name] then return true end

	for CustomName, Info in Config.RoomWithCustom[SelectedRoom.Name] do
		if not script:FindFirstChild(CustomName) then
			Warner(CustomName, "does not exist")
			continue
		end
		
		--// Calling custom check
		local CustomChecker = require(script[CustomName])
		local Success, Result = pcall(CustomChecker.Check, Context, Info)

		if not Success then
			Warner(CustomName, `errored ({Result})`)
		elseif Result == nil then
			Warner(CustomName, "has invalid settings")
		elseif Result == false then
			return false
		end
	end

	return true
end

return RoomCustoms