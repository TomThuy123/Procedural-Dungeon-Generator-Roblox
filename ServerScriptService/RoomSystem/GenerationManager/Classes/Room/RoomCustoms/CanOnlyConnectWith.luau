local module = {}

function module.Check(Context, Info)
	local CurrData = Context.CurrData
	local ConnDoorway = Context.ConnDoorway
	local ConnRoom = Context.ConnRoom
	local Map = Context.Map
	
	if typeof(Info) ~= "table" or typeof(Info.RoomType) ~= "string" then
		return nil
	end

	return CurrData.RoomType == Info.RoomType
end

return module
