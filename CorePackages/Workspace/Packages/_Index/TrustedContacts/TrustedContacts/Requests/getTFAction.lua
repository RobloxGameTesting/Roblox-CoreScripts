local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local HttpService = game:GetService("HttpService")
local Http = require(parent.Http)
local myHttpRequest = require(TrustedContacts.Networking.myHttpRequest)
local TFActionsEnum = require(TrustedContacts.TrustedFriendActions.TFActionsEnum)
local FFlagTFPassQRCodeSource = require(TrustedContacts.Flags.FFlagTFPassQRCodeSource)

return function(profileId, p)
	local text = string.format("%s/profile-platform-api/v1/profiles/get", Http.Url.APIS_URL)
	local json, text2

	if FFlagTFPassQRCodeSource then
		local value = {
			friendRequestToken = p and p.friendRequestToken or nil,
			isQrCodeFlow = if p and p.sentFromQrCode then true else nil,
		}
		if next(value) then
			json = HttpService:JSONEncode(value)
		end
	elseif p and p.friendRequestToken and type(p.friendRequestToken) == "table" then
		text2 = table.concat(p.friendRequestToken, ",")
	else
		text2 = nil
	end

	local v = {
		postBody = {
			profileType = "User",
			profileId = profileId,
			components = {
				{
					component = "TrustedFriendActions",
					context = if FFlagTFPassQRCodeSource then json else text2,
				},
			},
		},
	}

	return myHttpRequest(text, "POST", v):andThen(function(p)
		return p
			and p.responseBody
			and p.responseBody.components
			and p.responseBody.components.TrustedFriendActions
			and p.responseBody.components.TrustedFriendActions.action
			or nil
	end)
end