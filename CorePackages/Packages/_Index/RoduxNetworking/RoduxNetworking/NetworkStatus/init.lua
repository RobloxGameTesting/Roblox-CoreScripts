return function(p)
	return {
		getStatus = require(script.getStatus)(p),
		setStatus = require(script.setStatus)(p),
		installReducer = require(script.installReducer)(p),

		Enum = {
			Status = require(script.EnumNetworkStatus),
		},
	}
end