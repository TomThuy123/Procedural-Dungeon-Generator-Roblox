export type RoomState = "Free" | "SoftDeadEnd" | "HardDeadEnd"

type DoorwayConnection = {
	RoomID: number,
	DoorwayIdConn: string,
}

type ParentRoomLink = {
	RoomID: number?,
	DoorwayIdChild: string?,
	DoorwayIdParent: string?,
}

export type ContextType = {
	CurrData: RoomData,
	ConnDoorway: Model,
	ConnRoom: Model,
	ConnProxy: Model,
	Map: string,
	Config: {[string]: any},
	RoomObject: any,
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