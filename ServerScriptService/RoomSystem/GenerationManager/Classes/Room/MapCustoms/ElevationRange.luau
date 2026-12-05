--// Types
local RoomTypes = require(script.Parent.Parent.CustomTypes)
type ContextType = RoomTypes.ContextType

local module = {}

function module.Check(Context: ContextType, Info): boolean?
	local ConnProxy = Context.ConnProxy
	local RoomObject = Context.RoomObject
	
	if typeof(Info) ~= "table" then return nil end
	if Info.Min ~= nil and typeof(Info.Min) ~= "number" then return nil end
	if Info.Max ~= nil and typeof(Info.Max) ~= "number" then return nil end
	
	local Min = Info.Min or -math.huge
	local Max = Info.Max or math.huge
	
	local StarterRoom = RoomObject.RoomData[1].Model
	
	local Distance = ConnProxy:GetPivot().Position.Y - StarterRoom:GetPivot().Position.Y
	return Distance >= Min and Distance <= Max 
end

return module
