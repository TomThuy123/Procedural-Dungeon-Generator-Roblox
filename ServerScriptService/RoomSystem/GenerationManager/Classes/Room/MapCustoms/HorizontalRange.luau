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
	
	local Min = Info.Min or 0
	local Max = Info.Max or math.huge
	
	local StarterRoom = RoomObject.RoomData[1].Model
	
	local Offset = ConnProxy:GetPivot().Position - StarterRoom:GetPivot().Position
	local Distance = Vector2.new(Offset.X, Offset.Z).Magnitude
	return Distance >= Min and Distance <= Max 
end

return module
