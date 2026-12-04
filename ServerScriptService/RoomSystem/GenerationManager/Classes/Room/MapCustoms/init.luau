--// Types
local RoomTypes = require(script.Parent.CustomTypes)
type ContextType = RoomTypes.ContextType

local MapCustoms = {}

local Warned = {}

local function Warner(CustomName: string, Message: string)
	if Warned[CustomName] then return end
	Warned[CustomName] = true
	warn(`MapCustoms: "{CustomName}" {Message}, skipping`)
end

function MapCustoms.CheckCustom(Context: ContextType): boolean?
	local Config = Context.Config

	if not Config.MapWithCustom then return true end

	for CustomName, Info in Config.MapWithCustom do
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

return MapCustoms