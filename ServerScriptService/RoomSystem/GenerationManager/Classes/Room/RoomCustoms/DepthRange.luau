--// Types
local RoomTypes = require(script.Parent.Parent.CustomTypes)
type ContextType = RoomTypes.ContextType
type RoomData = RoomTypes.RoomData

local module = {}

local function GetDepth(Data: RoomData, RoomData): number
	local Depth = Data.Model:GetAttribute("RoomDepth")
	if Depth then return Depth end
	
	--// Recursive Memoization
	local ParentID = Data.ParentRoom.RoomID
	Depth = if ParentID then GetDepth(RoomData[ParentID], RoomData) + 1 else 0
	Data.Model:SetAttribute("RoomDepth", Depth)
	return Depth
end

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
	local CurrentDepth = GetDepth(CurrData, RoomData) + 1

	return CurrentDepth >= Min and CurrentDepth <= Max 
end

return module