--[[

[1] = {
    RoomType = "RoomA1";
    RoomID = 1;

    Connections = {
        Door1 = {
            RoomID = 2;
            DoorwayIdConn = "Door2";
        };

        Door2 = {
            RoomID = 4;
            DoorwayIdConn = "Door4";
        };
    };

    ParentRoom = {
        RoomID = 4;
        DoorwayIdCurr = "Door2";
    };

    State = "Free";
}

]]--