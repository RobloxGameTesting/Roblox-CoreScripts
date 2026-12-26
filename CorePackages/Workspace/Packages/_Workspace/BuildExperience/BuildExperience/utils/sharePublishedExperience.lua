local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local Localization = require(parent.Localization)
local React = require(parent.React)
local UniversalShareSheet = require(parent.ShareSheet).UniversalShareSheet
local SharedFlags = require(parent.SharedFlags)

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local createExperienceShareLink = require(BuildExperience.utils.createExperienceShareLink)
local FFlagEnableShareSheet = SharedFlags.FFlagEnableShareSheet
local isSubjectToDesktopPolicies = SharedFlags.isSubjectToDesktopPolicies
local DataHydration = if FFlagEnableShareSheet then require(parent.DataHydration) else nil
local Signals = if FFlagEnableShareSheet then require(parent.Signals) else nil
local SignalsReact = if FFlagEnableShareSheet then require(parent.SignalsReact) else nil

local function getGameShareUrl(telemetryId: number): string -- 2 equivalent calls inferred from this helper
	return `https://www.roblox.com/games/{telemetryId}`
end

local function formatSuccessSnackbarText(list)
	local item = list[1]
	return LocalizationStrings.formatGameSharedWithTarget(if item then item.displayName else "")
end

local function sharePublishedExperience(telemetryId: number, p: string?)
	local gameShareUrl = getGameShareUrl(telemetryId) -- inferred equivalent call
	local v

	if FFlagEnableShareSheet then
		UniversalShareSheet.show({
			context = "BuildExperienceGameShare",
			telemetryId = tostring(telemetryId),
			formatSuccessSnackbarText = formatSuccessSnackbarText,
			messagePlaceholder = if p then LocalizationStrings.formatShareExperience(p) else nil,

			url = gameShareUrl,
		})

		v = nil
	else
		if isSubjectToDesktopPolicies() then
			default:setClipboardText({
				text = gameShareUrl,
				context = "BuildExperienceGameShare",
			})

			return {
				url = gameShareUrl,
				copiedToClipboard = true,
			}
		end
		default:shareUrl({
			url = gameShareUrl,
			context = "BuildExperienceGameShare",
		})

		v = {
			url = gameShareUrl,
			copiedToClipboard = false,
		}
	end

	return v
end

local useSharePublishedExperience = if FFlagEnableShareSheet
	then function(p: number?)
		local text = if p then tostring(p) else nil
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				if text == nil then
					return nil
				end
				return DataHydration.Game.getGameInfoStore(p).getAndFetchGameInfo(text).data(p)
			end)
		end, { text })
		local signalState = SignalsReact.useSignalState(computed)

		local name
		if signalState and not signalState.isUnavailable and signalState.name ~= "" then
			name = signalState.name
		end

		local localization = Localization.Hooks.useLocalization({
			gameShared = LocalizationStrings.SHARE_GAME_SHARED,
			messagePlaceholder = if name ~= nil
				then {
					LocalizationStrings.SHARE_EXPERIENCE,
					EXPERIENCE_NAME = name,
				}
				else nil,
		})

		local localizationRoact = React.useContext(Localization.LocalizationRoactContext)
		local formatSuccessSnackbarText2 = React.useCallback(function(list)
			local item = list[1]
			if item == nil or item.displayName == "" then
				return localization.gameShared
			end
			return localizationRoact:Format(LocalizationStrings.SHARE_GAME_SHARED_WITH_TARGET, {
				DISPLAY_NAME = item.displayName,
			})
		end, {
			localization.gameShared,
			localizationRoact,
		})
		local messagePlaceholder = localization.messagePlaceholder
		return React.useCallback(function(telemetryId: number)
			local function showShareSheet(url: string?)
				UniversalShareSheet.show({
					context = "BuildExperienceGameShare",

					recipientSource = UniversalShareSheet.RecipientSource.OneToOneFriends,
					telemetryId = tostring(telemetryId),
					formatSuccessSnackbarText = formatSuccessSnackbarText2,
					messagePlaceholder = messagePlaceholder,
					url = url or getGameShareUrl(telemetryId), -- inferred equivalent call
				})
			end
			if p ~= nil then
				createExperienceShareLink(p, false):andThen(showShareSheet, function()
					showShareSheet(nil)
				end)
			else
				showShareSheet(nil)
			end
		end, { formatSuccessSnackbarText2, messagePlaceholder, p })
	end
	else function()
		return React.useCallback(function(telemetryId: number)
			sharePublishedExperience(telemetryId, nil)
		end, {})
	end

return {
	getGameShareUrl = getGameShareUrl,
	sharePublishedExperience = sharePublishedExperience,
	useSharePublishedExperience = useSharePublishedExperience,
}