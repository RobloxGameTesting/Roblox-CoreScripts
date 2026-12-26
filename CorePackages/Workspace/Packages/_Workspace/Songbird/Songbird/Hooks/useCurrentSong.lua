local Songbird = script:FindFirstAncestor("Songbird")

local AssetFavorites = require(Songbird.Parent.AssetFavorites)
local Cryo = require(Songbird.Parent.Cryo)
local React = require(Songbird.Parent.React)
local ReactSceneUnderstanding = require(Songbird.Parent.ReactSceneUnderstanding)
local useAudioMetadata = require(Songbird.Hooks.useAudioMetadata)
local getAssetIdForAudioSource = require(Songbird.Common.getAssetIdForAudioSource)
local types = require(Songbird.types)
local logger = require(Songbird.logger)
local AnalyticActions = require(Songbird.Analytics.AnalyticActions)
local sendChromeWindowAnalytics = require(Songbird.Analytics.sendChromeWindowAnalytics)

local useMemo = React.useMemo
local useAudibleSounds = ReactSceneUnderstanding.useAudibleSounds
local useAssetFavoriting = AssetFavorites.useAssetFavoriting

local function useCurrentSong()
	local audibleSounds = useAudibleSounds()

	local sounds = useMemo(function()
		return Cryo.List.filter(audibleSounds, function(audibleSound)
			return getAssetIdForAudioSource(audibleSound) ~= nil
		end)
	end, { audibleSounds })

	local result = useMemo(function()
		return Cryo.List.map(sounds, function(sound)
			return getAssetIdForAudioSource(sound)
		end)
	end, { sounds })

	local audioMetadata = useAudioMetadata(result)

	local assetFavoriting = useAssetFavoriting(result)

	local result2 = useMemo(
		function()
			logger:info(`determining currently playing song from {#sounds} audio sources...`)

			for _, sound in sounds do
				local assetId = getAssetIdForAudioSource(sound)

				if not assetId then
					continue
				end

				local metadata = audioMetadata.getByAssetId(assetId)
				local meetsCriteria = true

				logger:info(
					`processing audio source: {sound} (AssetId: {assetId}, Path: {sound:GetFullName()})`
				)

				if not metadata then
					logger:warning("no metadata found. skipping...")
				else
					if metadata.AudioType then
						if metadata.AudioType == Enum.AudioSubType.Music then
							logger:debug(`{metadata.Title} is classified as music. checking if it meets criteria...`)
						else
							logger:debug(
								`{metadata.Title} is not classified as music. instead classified as: {metadata.AudioType.Name}. skipping...`
							)
							continue
						end
					else
						logger:debug(`{metadata.Title} has no AudioSubType classification. skipping...`)
						continue
					end

					if not metadata.RecordingCode or metadata.RecordingCode == "" then
						logger:debug(`{metadata.Title} does not meet criteria (no recording code found)`)
						meetsCriteria = false
					end

					if meetsCriteria then
						logger:info(`{metadata.Title} meets criteria`)
					end

					local function toggleFavorite()
						return assetFavoriting.toggleFavorite(assetId)
							:andThen(function(flag)
								if flag then
									sendChromeWindowAnalytics({ assetId = assetId, action = AnalyticActions.Like })
								else
									sendChromeWindowAnalytics({ assetId = assetId, action = AnalyticActions.Unlike })
								end
							end)
							:catch(function(err)
								logger:warning(err)
							end)
					end

					return {
						sound = sound,
						metadata = metadata,
						meetsCriteria = meetsCriteria,
						isFavorited = assetFavoriting.getByAssetId(assetId),
						toggleFavorite = toggleFavorite,
					}
				end
			end

			return nil
		end,
		{
			audioMetadata.getByAssetId,
			sounds,
			assetFavoriting.getByAssetId,
			assetFavoriting.toggleFavorite,
		}
	)

	return result2
end

return useCurrentSong