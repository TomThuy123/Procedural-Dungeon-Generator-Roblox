--// Types
local RoomTypes = require(script.Parent.CustomTypes)

type RoomData = RoomTypes.RoomData

local Backtrack = {}

function Backtrack:Backtrack(): Model?
	--// Backtrack loop
	while self.SoftBacktrackCounter < self.SoftBacktrackCap do
		if not self:DeleteRoom() then return nil end
		self.SoftBacktrackCounter += 1
		--// Generate New Room
		local ConnRoom: Model? = self:AssessCurrRoom()

		if ConnRoom then return ConnRoom end
	end

	return nil
end

function Backtrack:DeleteRoom(): Model?
	--// State Storage
	local StateStorage = self.StateStorage
	local Free : {[number]: RoomData} = StateStorage.Free
	local HardDeadEnd : {[number]: RoomData} = StateStorage.HardDeadEnd
	
	--// Validation
	if next(Free) ~= nil then return nil end
	if next(HardDeadEnd) == nil then return nil end
	
	--// Seeded Selection List
	local HardRoomIDs = {}
	for RoomID, Data in pairs(HardDeadEnd) do
		if not Data.ParentRoom.RoomID then continue end
		table.insert(HardRoomIDs, RoomID)
	end
	table.sort(HardRoomIDs)
	if #HardRoomIDs == 0 then return nil end
	
	--// Seeded Selection
	local RandomIndex: number = self.RNG:NextInteger(1, #HardRoomIDs)
	local SelectedID: number = HardRoomIDs[RandomIndex]
	
	--// Data Info
	local LeafData: RoomData = HardDeadEnd[SelectedID]
	local ParentData: RoomData = self.RoomData[LeafData.ParentRoom.RoomID]
	
	--// IDs Info
	local LeafID: number = LeafData.RoomID
	local ParentID: number = ParentData.RoomID
	
	--// Doorways Info
	local ParentDoorwayName: string = LeafData.ParentRoom.DoorwayIdParent
	local LeafDoorwayName: string = LeafData.ParentRoom.DoorwayIdChild
	
	if not ParentData.Model.Doorway:FindFirstChild(ParentDoorwayName) or not LeafData.Model.Doorway:FindFirstChild(LeafDoorwayName) then return nil end
	local ParentDoorway: Model = ParentData.Model.Doorway:WaitForChild(ParentDoorwayName)
	local LeafDoorway: Model = LeafData.Model.Doorway:WaitForChild(LeafDoorwayName)
	
	--// Unregistering connections
	LeafData.Neighbours[ParentID] = nil
	ParentData.Neighbours[LeafID] = nil
	
	ParentDoorway:SetAttribute("Connected", false)
	LeafDoorway:SetAttribute("Connected", false)
	
	ParentData.Connections[ParentDoorwayName] = nil
	LeafData.Connections[LeafDoorwayName] = nil
	
	HardDeadEnd[LeafID] = nil
	self.TotalRoomCount -= 1
	self.RoomData[LeafID] = nil
	self.RoomCount[LeafData.RoomType] -= 1
	table.insert(ParentData.FreeDoorway, ParentDoorwayName)
	self:UpdateRoomState(ParentData)
	
	--// Deletion
	LeafData.Model:Destroy()
	
	return ParentData.Model
end

return Backtrack
