local Map = {
	RoomWithCustom = {
		RoomA7 = {
			CanOnlyConnectWith = {
				RoomType = {["RoomA5"] = true; ["RoomA7"] = true}
			};
			DepthRange = { Min = 5 }
		};
		RoomA4 = {
			CanOnlyConnectWith = {
				RoomType = {["RoomA2"] = true}
			};
		};
	};
	MapWithCustom = {
		HorizontalRange = {
			Max = 50
		}
	};
	
}

return Map
