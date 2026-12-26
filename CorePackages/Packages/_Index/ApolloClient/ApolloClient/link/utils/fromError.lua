local FromError = {}
local utilities = require(script.Parent.Parent.Parent.utilities)
local Observable = utilities.Observable

function FromError.fromError(message)
	return Observable.new(function(resolve)
		resolve:error(message)
	end)
end

return FromError