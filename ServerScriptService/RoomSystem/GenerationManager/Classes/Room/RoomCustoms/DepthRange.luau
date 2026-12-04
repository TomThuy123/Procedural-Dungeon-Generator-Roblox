--// Types
local RoomTypes = require(script.Parent.Parent.CustomTypes)
type ContextType = RoomTypes.ContextType

local module = {}

function module.Check(Context: ContextType, Info): boolean?
	local CurrData = Context.CurrData
	local RoomData = Context.RoomObject.RoomData

	--// Validation
	if typeof(Info) ~= "table" then return nil end
	if Info.Min ~= nil and typeof(Info.Min) ~= "number" then return nil end
	if Info.Max ~= nil and typeof(Info.Max) ~= "number" then return nil end

	local Min = Info.Min or 0
	local Max = Info.Max or math.huge

	--// Depth Calculation
	local CurrentDepth = 2 
	local CurrentRoomData = CurrData

	while CurrentRoomData.ParentRoom.RoomID ~= nil do
		CurrentDepth += 1
		CurrentRoomData = RoomData[CurrentRoomData.ParentRoom.RoomID]
	end

	return CurrentDepth >= Min and CurrentDepth <= Max 
end

return module