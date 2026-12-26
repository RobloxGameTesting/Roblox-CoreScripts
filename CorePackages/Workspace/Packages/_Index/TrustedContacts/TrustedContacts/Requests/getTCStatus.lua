local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local Url = require(parent.Http).Url

local myHttpRequest = require(TrustedContacts.Networking.myHttpRequest)

return function(p)
	local text = string.format("%s/my/trusted-friends/%s/status", Url.FRIEND_URL, tostring(p))

	return myHttpRequest(text, "GET"):andThen(function(p)
		return p and p.responseBody and p.responseBody.status
	end)
end