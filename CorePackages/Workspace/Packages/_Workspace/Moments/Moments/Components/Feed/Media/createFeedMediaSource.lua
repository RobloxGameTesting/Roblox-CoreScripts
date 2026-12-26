local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local MomentsCommon = require(parent.MomentsCommon)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local FFlagMomentsModeratedMomentPage = require(Moments.Flags.FFlagMomentsModeratedMomentPage)
local FFlagMomentsRenderAvatarPostsInFeed = require(parent.SharedFlags).FFlagMomentsRenderAvatarPostsInFeed
local FFlagMomentsServeEDPVideos = require(parent.SharedFlags).FFlagMomentsServeEDPVideos

local GameGetPlayabilityStore =
	if FFlagMomentsServeEDPVideos then require(parent.DataHydration.GameGetPlayabilityStore) else nil

local isVideoEligibleForPlayability =
	if FFlagMomentsServeEDPVideos then require(parent.VideoUtils).isVideoEligibleForPlayability else nil

local toMediaItem = require(script.Parent.toMediaItem)

local function hasMedia(p): boolean -- 3 equivalent calls inferred from this helper
	if FFlagMomentsRenderAvatarPostsInFeed and p.kind == "avatarMoment" then
		return p.moment.metadata ~= nil
	end
	if p.kind ~= "moment" then
		return false
	end
	local moment = p.moment
	return moment ~= nil and moment.metadata ~= nil
end

local function createFeedMediaSource(p, getPlaybackActive, getCanAutoPlay)
	local v = if FFlagMomentsServeEDPVideos then {} else nil

	local fn = if FFlagMomentsServeEDPVideos
		then function(p, p2)
			if not hasMedia(p) then -- inferred equivalent call
				return false
			end
			local moment = p.moment
			if moment.entityType ~= "edpVideo" then
				return true
			end

			local universeId = moment.metadata.universeId
			if universeId == nil or universeId <= 0 then
				return false
			end
			local text = tostring(universeId)
			local v2 = v[text]
			if v2 == nil then
				v2 = GameGetPlayabilityStore(false).getPlayability(text)
				v[text] = v2
			end
			local status = v2.status(p2)
			return isVideoEligibleForPlayability(status == "Ready", v2.data(p2))
		end
		else nil

	local function getItems(p2)
		local items = p.getItems(p2)
		local mediaItems = {}
		for _, item in items do
			if not FFlagMomentsServeEDPVideos or fn(item, p2) then
				local mediaItem = toMediaItem(item, { includeLocalTts = true })
				if mediaItem ~= nil then
					table.insert(mediaItems, mediaItem)
				end
			end
		end
		return mediaItems
	end

	local function fn2(p2)
		local items = p.getItems(p2)
		local currentIndex = p.getCurrentIndex(p2)
		local count = 0
		for i = 1, math.min(currentIndex - 1, #items) do
			if if FFlagMomentsServeEDPVideos then fn(items[i], p2) else hasMedia(items[i]) then -- inferred equivalent call
				count += 1
			end
		end
		local item = items[currentIndex]
		if item ~= nil and (if FFlagMomentsServeEDPVideos then fn(item, p2) else hasMedia(item)) then -- inferred equivalent call
			return count + 1
		end

		return count + 0.5
	end

	return {
		getActiveIndex =
			if FFlagMomentsModeratedMomentPage or FFlagMomentsServeEDPVideos then fn2 else p.getCurrentIndex,
		getItems = getItems,
		getPlaybackActive = getPlaybackActive,
		getCanAutoPlay = getCanAutoPlay,
	}
end

return createFeedMediaSource