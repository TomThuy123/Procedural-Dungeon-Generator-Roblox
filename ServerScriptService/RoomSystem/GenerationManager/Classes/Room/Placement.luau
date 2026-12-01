local Placement = {}

function Placement.AlignRoom(CurrDoorway: Model, ConnRoom: Model, ConnDoorway: Model)
	local CurrDoorPivot: CFrame = CurrDoorway.DoorPivot.WorldCFrame
	local ConnDoorPivot: CFrame = ConnDoorway.DoorPivot.WorldCFrame
	local ConnDoorOffset: CFrame = ConnRoom:GetPivot():ToObjectSpace(ConnDoorPivot)
	local TargetConnDoorCFrame: CFrame = CurrDoorPivot * CFrame.Angles(0, math.pi, 0)

	ConnRoom:PivotTo(TargetConnDoorCFrame * ConnDoorOffset:Inverse())
end

function Placement.CheckCollision(RoomModel: Model): boolean
	local Params = OverlapParams.new()
	Params.CollisionGroup = "RoomBoundary"
	Params.ExcludeInstances = {RoomModel}
	Params.RespectCanCollide = false
	Params.MaxParts = 1

	for _, Boundary: BasePart in RoomModel.BoundaryBoxes:GetChildren() do
		local Results = workspace:GetPartBoundsInBox(
			Boundary.CFrame,
			Boundary.Size - Vector3.new(0.02, 0.02, 0.02),
			Params
		)

		if #Results > 0 then return true end
	end

	return false
end

return Placement
