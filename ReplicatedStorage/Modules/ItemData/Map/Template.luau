local Map = {
	RoomWithCustom = {
		RoomA7 = {
			CanOnlyConnectWith = {
				RoomType = {["RoomA5"] = true; ["RoomA7"] = true}
			};
			DepthRange = { Min = 20 }
		};
		RoomA5 = {
			DepthRange = { Max = 19 }
		};
		
	};
	MapWithCustom = {
		MaxRoomCount = {
			RoomA7 = 30;
		};
		ElevationRange = {
			Min = -50;
			Max = 50;
		};
		HorizontalRange = {
			Min = -50;
			Max = 50;
		};
	};
	
}

return Map
