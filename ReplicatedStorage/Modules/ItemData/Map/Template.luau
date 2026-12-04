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
		ElevationRange = {
			Min = -50;
			Max = 50;
		};
		HorizontalRange = {
			Min = -5000;
			Max = 5000;
		};
	};
	
}

return Map
