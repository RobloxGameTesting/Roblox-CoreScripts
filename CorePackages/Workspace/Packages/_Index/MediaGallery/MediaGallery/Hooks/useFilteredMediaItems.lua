local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local React = require(parent.React)

local VideoUtils = require(parent.VideoUtils)
local useCanDevicePlayVideoPreview = VideoUtils.useCanDevicePlayVideoPreview
local EdpVideoBlockingConfig = VideoUtils.EdpVideoBlockingConfig

local useIsVideoEligible = require(parent.GameTile).useIsVideoEligible
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local LoggingProtocol = require(parent.LoggingProtocol)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local reportWarning = DiscoveryAnalytics.Points.reportWarning

local isYouTubeVideo = require(MediaGallery.isYouTubeVideo)
local isValidIdentifier = require(MediaGallery.isValidIdentifier)

local MediaGalleryTypes = require(MediaGallery.MediaGalleryTypes)

local function useFilteredMediaItems(items, p: string, appPage: string)
	local appPolicy = useAppPolicy(function(p)
		return p.getShowVideoThumbnails()
	end)

	local isVideoEligible = useIsVideoEligible(p)
	local v = not isValidIdentifier(p) or isVideoEligible

	local canDevicePlayVideoPreview = useCanDevicePlayVideoPreview(EdpVideoBlockingConfig, p, appPage)

	return React.useMemo(
		function()
			local result = canDevicePlayVideoPreview()
			local v2 = result and v
			local found = false
			for _, item in items do
				if isValidIdentifier(item.videoId) and not isYouTubeVideo(item.assetTypeId) then
					found = true
					break
				end
			end

			local v3 = found and v
			local result2 = {}
			for _, item in items do
				local youTubeVideo = isYouTubeVideo(item.assetTypeId)

				if youTubeVideo then
					if not v3 and appPolicy then
						table.insert(result2, item)
					end
				elseif isValidIdentifier(item.videoId) then
					if v2 then
						table.insert(result2, item)
					end
				elseif isValidIdentifier(item.imageId) then
					table.insert(result2, item)
				else
					reportWarning(
						LoggingProtocol.default,
						"MediaGallery",
						"Dropping non-video MediaItem with invalid imageId",
						{
							appPage = appPage,
							assetTypeId = tostring(item.assetTypeId),
							hasVideoId = tostring(isValidIdentifier(item.videoId)),
							hasVideoHash = tostring(isValidIdentifier(item.videoHash)),
							hasVideoTitle = tostring(item.videoTitle ~= nil and item.videoTitle ~= ""),
						}
					)
				end
			end

			return result2
		end,
		{
			items,
			appPolicy,
			v,
			canDevicePlayVideoPreview,
			appPage,
		}
	)
end

return useFilteredMediaItems