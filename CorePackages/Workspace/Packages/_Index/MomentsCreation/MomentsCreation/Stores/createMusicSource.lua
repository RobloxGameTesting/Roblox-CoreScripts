local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Dash = require(parent.Dash)
local MomentsCommon = require(parent.MomentsCommon)

local Constants = require(MomentsCreation.Constants)
local Music = require(MomentsCreation.Types.Music)

local FFlagMomentsCreationSkipRecordingCodeFilter = require(MomentsCreation.Flags.FFlagMomentsCreationSkipRecordingCodeFilter)

local FFlagMomentsCreationMusicSkipMetadataFetch = require(MomentsCreation.Flags.FFlagMomentsCreationMusicSkipMetadataFetch)

local FFlagMomentsCreationAudioSearchV2SortType = require(MomentsCreation.Flags.FFlagMomentsCreationAudioSearchV2SortType)

local reportMusicSearchCounts = MomentsCommon.Analytics.reportMusicSearchCounts

local function formatMusic(audioMetadataAsync)
	local result = {}

	for _, item in audioMetadataAsync do
		local assetId = tonumber(item.AssetId)
		if assetId ~= nil and (FFlagMomentsCreationSkipRecordingCodeFilter or item.RecordingCode ~= nil) then
			table.insert(result, {
				Artist = item.Artist,
				AssetId = assetId,
				AudioType = item.AudioType,
				Duration = item.Duration,
				RecordingCode = item.RecordingCode,
				Title = item.Title,
			})
		end
	end
	return result
end

local function formatSearchResults(currentPage)
	local result = {}
	local count = 0
	for _, item in currentPage do
		local id = item.Id
		if id == nil then
			continue
		end
		if Dash.includes(Constants.SearchMusicCreatorDenylist, item.Creator.Id) then
			continue
		end

		count += 1

		if item.Purchasable ~= false then
			table.insert(result, {
				Artist = item.Artist,
				AssetId = id,
				AudioType = item.AudioType,
				Duration = item.Duration,
				Title = item.Title,
			})
		end
	end
	return result, count
end

local function createMusicSource(p)
	local function getAssetService() -- 2 equivalent calls inferred from this helper
		return p or game:GetService("AssetService")
	end

	local function formatPage(assetService, currentPage)
		if FFlagMomentsCreationMusicSkipMetadataFetch and FFlagMomentsCreationSkipRecordingCodeFilter then
			return formatSearchResults(currentPage)
		end

		local list = {}
		for _, item in currentPage do
			if not Dash.includes(Constants.SearchMusicCreatorDenylist, item.Creator.Id) then
				table.insert(list, item.Id)
			end
		end

		local audioMetadataAsync = if #list == 0 then {} else assetService:GetAudioMetadataAsync(list)
		return formatMusic(audioMetadataAsync), #audioMetadataAsync
	end

	return {
		searchMusic = function(searchKeyword: string, minDuration: number)
			local assetService = getAssetService() -- inferred equivalent call
			local audioSearchParams = Instance.new("AudioSearchParams")
			audioSearchParams.SearchKeyword = searchKeyword
			audioSearchParams.AudioSubType = Enum.AudioSubType.Music
			audioSearchParams.MinDuration = minDuration

			if FFlagMomentsCreationAudioSearchV2SortType then
				pcall(function()
					local audioSortType = Enum.AudioSortType
					if searchKeyword == "" then
						audioSearchParams.SortType = audioSortType.MostUsed
					else
						audioSearchParams.SortType = audioSortType.Relevance
					end
				end)
			end

			local audio = assetService:SearchAudio(audioSearchParams)
			local formattedPage, v = formatPage(assetService, audio:GetCurrentPage())

			reportMusicSearchCounts(v, #formattedPage, {
				queryPresent = searchKeyword ~= "",
			})

			local functions = {
				isFinished = function(): boolean
					return audio.IsFinished == true
				end,
				nextPage = function()
					audio:AdvanceToNextPageAsync()
					local formattedPage = formatPage(assetService, audio:GetCurrentPage())
					return formattedPage
				end,
			}
			return formattedPage, functions
		end,
		getMetadata = function(path)
			return formatMusic(getAssetService():GetAudioMetadataAsync(path)) -- inferred equivalent call
		end,
	}
end

return createMusicSource