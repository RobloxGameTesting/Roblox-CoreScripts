local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default

local fetchShareLink = require(script.Parent.fetchShareLink)
local readAppPolicy = require(script.Parent.readAppPolicy)

local function copyMomentShareLink(p)
	if p.feedItemId == nil or p.feedItemId == "" then
		return "Failed"
	end

	local success, result = pcall(fetchShareLink, p)
	if not success or not result then
		return "Failed"
	end

	local text = "Failed"
	local success2 = pcall(function()
		local appPolicy = readAppPolicy()
		local eligibleForCapturesFeature = appPolicy
			and appPolicy.EnableShareCaptureCTA
			and appPolicy.EligibleForCapturesFeature
			or false

		if not eligibleForCapturesFeature then
			default:setClipboardText({
				text = result,
				context = "MomentsFeed",
			})
			text = "Copied"
			return
		end

		default:shareUrl({
			url = result,
			context = "MomentsFeed",
		})
		text = "Shared"
	end)

	return if success2 then text else "Failed"
end

return copyMomentShareLink