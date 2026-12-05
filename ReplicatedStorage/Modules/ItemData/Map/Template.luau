local Map = {
	RoomWithCustom = {
		RoomA7 = {
			CanOnlyConnectWith = {
				RoomType = {["RoomA5"] = true; ["RoomA7"] = true}
			};
			DepthRange = { Min = 20 }
		};
		RoomA4 = {
			CanOnlyConnectWith = {
				RoomType = {["RoomA2"] = true}
			};
		};
	};
	MapWithCustom = {
	};
	
}

return Map
