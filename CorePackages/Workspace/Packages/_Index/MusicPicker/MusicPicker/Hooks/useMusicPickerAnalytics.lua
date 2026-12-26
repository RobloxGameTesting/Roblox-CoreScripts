local MusicPicker = script:FindFirstAncestor("MusicPicker")
local parent = MusicPicker.Parent

local React = require(parent.React)

local Songbird = require(parent.Songbird)
local sendAudioPlayerAnalytics = Songbird.Analytics.sendAudioPlayerAnalytics
local AnalyticActions = Songbird.Analytics.AnalyticActions

local MusicPickerTypes = require(MusicPicker.Types.MusicPickerTypes)

local function thumbnailIdFor(itemsById, id: number): string -- 4 equivalent calls inferred from this helper
	local item = itemsById[id]
	return if item ~= nil then tostring(item.thumbnailAssetId) else "-1"
end

local function useMusicPickerAnalytics(data)
	local source = data.source
	local previewingId = data.previewingId
	local savedIds = data.savedIds
	local itemsById = data.itemsById

	local ref = React.useRef(nil)
	React.useEffect(function()
		local current = ref.current
		local songId = if current ~= nil then current.songId else nil
		local songId2 = if previewingId ~= nil then tostring(previewingId) else nil
		if songId == songId2 then
			return
		end

		if current ~= nil then
			sendAudioPlayerAnalytics({
				action = AnalyticActions.AudioStopped,
				songId = current.songId,
				thumbnailId = current.thumbnailId,
				source = source,
			})
		end

		if previewingId ~= nil then
			local thumbnailId = thumbnailIdFor(itemsById, previewingId) -- inferred equivalent call
			sendAudioPlayerAnalytics({
				action = AnalyticActions.AudioPlay,
				songId = songId2,
				thumbnailId = thumbnailId,
				source = source,
			})
			ref.current = { songId = songId2, thumbnailId = thumbnailId }
		else
			ref.current = nil
		end
	end, { previewingId, source, itemsById })

	local ref2 = React.useRef(source)
	ref2.current = source
	React.useEffect(function()
		return function()
			local current = ref.current
			if current ~= nil then
				sendAudioPlayerAnalytics({
					action = AnalyticActions.AudioStopped,
					songId = current.songId,
					thumbnailId = current.thumbnailId,
					source = ref2.current,
				})
				ref.current = nil
			end
		end
	end, {})

	local ref3 = React.useRef(nil)
	React.useEffect(function()
		local current = ref3.current
		ref3.current = savedIds

		if current == nil then
			return
		end

		for songId, savedId in savedIds do
			if savedId and not current[songId] then
				sendAudioPlayerAnalytics({
					action = AnalyticActions.Like,
					songId = tostring(songId),
					thumbnailId = thumbnailIdFor(itemsById, songId), -- inferred equivalent call
					source = source,
				})
			end
		end
		for songId, v in current do
			if v and not savedIds[songId] then
				sendAudioPlayerAnalytics({
					action = AnalyticActions.Unlike,
					songId = tostring(songId),
					thumbnailId = thumbnailIdFor(itemsById, songId), -- inferred equivalent call
					source = source,
				})
			end
		end
	end, { savedIds, source, itemsById })

	return React.useCallback(function(songId: number)
		sendAudioPlayerAnalytics({
			action = AnalyticActions.AudioPause,
			songId = tostring(songId),
			thumbnailId = thumbnailIdFor(itemsById, songId), -- inferred equivalent call
			source = source,
		})
	end, { source, itemsById })
end

return useMusicPickerAnalytics