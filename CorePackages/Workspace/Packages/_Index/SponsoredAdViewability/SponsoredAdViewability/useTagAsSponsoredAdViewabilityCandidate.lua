local SponsoredAdViewability = script:FindFirstAncestor("SponsoredAdViewability")
local parent = SponsoredAdViewability.Parent

local React = require(parent.React)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local sponsoredAdViewabilityRegistry = require(script.Parent.sponsoredAdViewabilityRegistry)
local sponsoredAdViewabilityTypes = require(script.Parent.sponsoredAdViewabilityTypes)

local function useTagAsSponsoredAdViewabilityCandidate(p, data)
	local encryptedAdTrackingData = if data then data.encryptedAdTrackingData else nil
	local tileType = if data then data.tileType else nil
	local mediaType = if data then data.mediaType else nil
	local videoPlaybackStateRef = if data then data.videoPlaybackStateRef else nil
	local videoSource = if data then data.videoSource else nil
	local isFullscreen = if data then data.isFullscreen else nil

	React.useEffect(
		function()
			if encryptedAdTrackingData == nil or tileType == nil or mediaType == nil then
				return
			end

			local current = p.current
			if current == nil then
				return
			end

			return sponsoredAdViewabilityRegistry.bind(current, {
				encryptedAdTrackingData = encryptedAdTrackingData,
				tileType = tileType,
				mediaType = mediaType,
				videoPlaybackStateRef = videoPlaybackStateRef,
				videoSource = videoSource,
				isFullscreen = isFullscreen,
			})
		end,
		{
			encryptedAdTrackingData,
			tileType,
			p,
			mediaType,
			videoPlaybackStateRef,
			videoSource,
			isFullscreen,
		}
	)
end

return useTagAsSponsoredAdViewabilityCandidate