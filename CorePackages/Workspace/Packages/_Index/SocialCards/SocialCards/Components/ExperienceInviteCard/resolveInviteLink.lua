local parent = script.Parent
local socialCardsParent = parent:FindFirstAncestor("SocialCards").Parent

local HttpClient = require(socialCardsParent.HttpClient)
local UrlBase = require(socialCardsParent.UrlBuilder).UrlBase

local InviteTypes = require(parent.InviteTypes)
local toId = require(parent.toId)
local toNonEmptyString = require(parent.toNonEmptyString)

local function decode(p, p2)
	local v = if typeof(p) == "table" then p else {}
	local notificationExperienceInviteData = v.notificationExperienceInviteData
	if typeof(notificationExperienceInviteData) ~= "table" then
		error("Malformed resolve-link response")
	end

	if toId(notificationExperienceInviteData.universeId) ~= p2.universeId then
		return nil
	end
	local launchData = toNonEmptyString(notificationExperienceInviteData.launchData)
	local placeId = toId(notificationExperienceInviteData.placeId)
	if notificationExperienceInviteData.status ~= "Valid" or placeId == nil then
		return { placeId = p2.rootPlaceId, launchData = launchData }
	end
	return {
		placeId = placeId,
		gameInstanceId = toNonEmptyString(notificationExperienceInviteData.instanceId),
		launchData = launchData,
	}
end

local function resolveInviteLink(linkId: string, p, network)
	local fetched = HttpClient.fetch({
		method = "POST",
		url = UrlBase.APIS .. "/sharelinks/v1/resolve-link",
		body = { linkId = linkId, linkType = "NotificationExperienceInvite" },
		headers = { Accept = "application/json" },
		analyticsKey = "social-cards.resolve-invite-link",
		decode = function(text)
			return decode(text, p)
		end,
		retry = false,
		network = network,
	})
	return HttpClient.asPromise(fetched):timeout(5):catch(function()
		return nil
	end)
end

return resolveInviteLink