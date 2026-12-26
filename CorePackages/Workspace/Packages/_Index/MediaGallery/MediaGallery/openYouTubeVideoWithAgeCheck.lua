local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")

local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local CentralOverlay = require(parent.CentralOverlay)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local function openYouTubeVideoWithAgeCheck(p: string, title: string?, callback, callback2)
	if not p or #p == 0 then
		return
	end

	local function doOpen()
		local url = `https://www.youtube-nocookie.com/embed/{p}?autoplay=1&controls=0&modestbranding=1&rel=0&loop=0&cc_load_policy=0&playsinline=0`
		local json = HttpService:JSONEncode({
			url = url,
			title = title or "",
			animated = true,
		})
		GuiService:BroadcastNotification(json, 23)

		if callback2 then
			callback2()
		end
	end

	if getAppFeaturePolicies().getShowYouTubeAgeAlert() then
		callback(SetCentralOverlay(CentralOverlayType.LeaveRobloxAlert, { continueFunc = doOpen }))
	else
		doOpen()
	end
end

return openYouTubeVideoWithAgeCheck