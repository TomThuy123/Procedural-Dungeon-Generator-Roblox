--// Types
local RoomTypes = require(script.Parent.Parent.CustomTypes)
type ContextType = RoomTypes.ContextType

local module = {}

function module.Check(Context: ContextType, Info): boolean?
	local ConnRoom = Context.ConnRoom
	local RoomObject = Context.RoomObject
	
	if typeof(Info) ~= "table" then return nil end
	
	local RoomType = ConnRoom.Name
	local Limit = Info[RoomType]

	if Limit == nil then return true end
	if typeof(Limit) ~= "number" then return nil end

	return (RoomObject.RoomCount[RoomType] or 0) < Limit
end

return module
