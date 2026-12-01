export type RoomState = "Free" | "SoftDeadEnd" | "HardDeadEnd"

type DoorwayConnection = {
	RoomID: number,
	DoorwayIdConn: string,
}

type ParentRoomLink = {
	RoomID: number?,
	DoorwayIdCurr: string?,
	DoorwayIdConn: string?,
}

export type RoomData = {
	RoomType: string,
	RoomID: number,
	Model: Model,
	Connections: {[string]: DoorwayConnection?},
	Neighbours: {[number]: boolean},
	ParentRoom: ParentRoomLink,
	FreeDoorway: {string},
	State: RoomState,
}

return {}