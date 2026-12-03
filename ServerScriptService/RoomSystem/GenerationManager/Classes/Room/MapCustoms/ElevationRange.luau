local module = {}

function module.Check(Context, Info)
	local CurrData = Context.CurrData
	local ConnDoorway = Context.ConnDoorway
	local ConnRoom = Context.ConnRoom
	local Map = Context.Map
	local RoomObject = Context.RoomObject
	
	if typeof(Info) ~= "table" then return nil end
	if Info.Min ~= nil and typeof(Info.Min) ~= "number" then return nil end
	if Info.Max ~= nil and typeof(Info.Max) ~= "number" then return nil end
	
	local Min = Info.Min or -math.huge
	local Max = Info.Max or math.huge
	
	local StarterRoom = RoomObject.RoomData[1].Model
	
	local Distance = ConnRoom:GetPivot().Position.Y - StarterRoom:GetPivot().Position.Y
	return Distance >= Min and Distance <= Max 
end

return module
