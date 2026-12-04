--// Types
local RoomTypes = require(script.Parent.Parent.CustomTypes)
type ContextType = RoomTypes.ContextType

local module = {}

function module.Check(Context: ContextType, Info): boolean?
	local CurrData = Context.CurrData
	
	if typeof(Info) ~= "table" or typeof(Info.RoomType) ~= "table" then
		return nil
	end
	
	return Info.RoomType[CurrData.RoomType] == true
end

return module
