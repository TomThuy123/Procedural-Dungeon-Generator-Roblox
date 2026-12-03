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
	
	local Min = Info.Min or 0
	local Max = Info.Max or math.huge
	
	local StarterRoom = RoomObject.RoomData[1].Model
	
	local Offset = ConnRoom:GetPivot().Position - StarterRoom:GetPivot().Position
	local Distance = Vector2.new(Offset.X, Offset.Z).Magnitude
	return Distance >= Min and Distance <= Max 
end

return module
