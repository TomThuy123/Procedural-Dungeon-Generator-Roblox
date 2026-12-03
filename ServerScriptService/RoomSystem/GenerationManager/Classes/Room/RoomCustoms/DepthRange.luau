local module = {}

function module.Check(Context, Info)
	local CurrData = Context.CurrData
	local ConnDoorway = Context.ConnDoorway
	local ConnRoom = Context.ConnRoom
	local Map = Context.Map
	local RoomData = Context.RoomObject.RoomData
	
	local CurrentDepth = 1
	local CurrentRoomData = CurrData
	
	while CurrentRoomData.ParentRoom.RoomID ~= nil do
		CurrentDepth += 1
		CurrentRoomData = RoomData[CurrentRoomData.ParentRoom.RoomID]
	end
	
	if typeof(Info) ~= "table" then return nil end

	local Min = Info.Min or 0
	local Max = Info.Max or math.huge
	
	return CurrentDepth >= Min and CurrentDepth <= Max 
end

return module
