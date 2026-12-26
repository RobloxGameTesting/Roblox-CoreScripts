local SocialContextToasts = script:FindFirstAncestor("SocialContextToasts")
local parent = SocialContextToasts.Parent

local t = require(parent.t)
local mutedError = require(parent.Loggers).mutedError

local strictInterface = t.strictInterface({
	toastType = t.string,
	friendId = t.string,
	universeId = t.string,
	placeId = t.string,
	actionType = t.string,
})

return function(object, p)
	local success, result = strictInterface(p)
	if not success then
		mutedError(result)
	end

	object:sendEventDeferred("SocialContextToast", "socialContextToastEvent", p)
end