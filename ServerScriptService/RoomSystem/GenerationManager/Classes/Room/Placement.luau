--// Services
local PhysicsService = game:GetService("PhysicsService")

--// Collision Group Setup
local BoundaryGroup = "RoomBoundary"

if not PhysicsService:IsCollisionGroupRegistered(BoundaryGroup) then
	PhysicsService:RegisterCollisionGroup(BoundaryGroup)
end
PhysicsService:CollisionGroupSetCollidable(BoundaryGroup, "Default", false)

--// Collision Query Params
local BoundaryParams = OverlapParams.new()
BoundaryParams.CollisionGroup = BoundaryGroup
BoundaryParams.RespectCanCollide = false
BoundaryParams.MaxParts = 1

local Placement = {}

--// Room Functions

function Placement.AlignRoom(CurrDoorway: Model, ConnRoom: Model, ConnDoorway: Model, ConnProxy: Model)
	local CurrDoorPivot: CFrame = CurrDoorway.DoorPivot.WorldCFrame
	local ConnDoorPivot: CFrame = ConnDoorway.DoorPivot.WorldCFrame
	local ConnDoorOffset: CFrame = ConnRoom:GetPivot():ToObjectSpace(ConnDoorPivot)
	local TargetConnDoorCFrame: CFrame = CurrDoorPivot * CFrame.Angles(0, math.pi, 0)

	ConnProxy:PivotTo(TargetConnDoorCFrame * ConnDoorOffset:Inverse())
end

function Placement.CheckCollision(RoomModel: Model): boolean
	for _, Boundary: BasePart in RoomModel.BoundaryBoxes:GetChildren() do
		local Results = workspace:GetPartBoundsInBox(
			Boundary.CFrame,
			Boundary.Size - Vector3.new(0.02, 0.02, 0.02),
			BoundaryParams
		)

		if #Results > 0 then return true end
	end

	return false
end

--// Door Functions

function Placement.SplitCompatibleDirections(CompatibleDirection: string): {[string]: boolean}
	local Directions = {}
	for _, Direction in string.split(CompatibleDirection, ",") do
		if Direction ~= "" then
			Directions[Direction] = true
		end
	end
	return Directions
end

function Placement.CheckDirectionCompatibility(CurrDoorway: Model, ConnDoorway: Model): boolean
	--// Type Validation
	assert(CurrDoorway:IsA("Model"), "Expected a doorway Model")
	assert(ConnDoorway:IsA("Model"), "Expected a doorway Model")

	--// Direction Validation
	local CurrCompatibleDirections: string = CurrDoorway:GetAttribute("CompatibleDirections")
	local ConnDirectionType: string = ConnDoorway:GetAttribute("DirectionType")
	if CurrCompatibleDirections == "Any" or CurrCompatibleDirections == "" then return true end
	local CurrCompatibleList = Placement.SplitCompatibleDirections(CurrCompatibleDirections)
	if CurrCompatibleList[ConnDirectionType] then return true end
	return false
end

return Placement
