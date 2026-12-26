local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local DataHydration = require(parent.DataHydration)
local UserProfileStore = require(parent.UserProfiles.Stores).UserProfileStore
local useExperienceBannerImage = require(parent.GameDetail).useExperienceBannerImage
local userCtaAction = require(parent.UserCtaCommon).Enums.UserCtaAction
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Types = require(GameJoinCard.Components.Actions.Types)
local TextKeys = require(GameJoinCard.Components.Actions.TextKeys)
local MobileGameJoinCard = require(GameJoinCard.Components.MobileGameJoinCard.MobileGameJoinCard)
local Types2 = require(script.Parent.Types)

local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailType = Foundation.Enums.ThumbnailType
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local DataStatus = DataHydration.DataStatus
local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType
local presenceStore = DataHydration.Presence.PresenceStore.get()
local userProfileStore = UserProfileStore.get()

local function noop() end

local function isInGame(presence): boolean -- 1 equivalent call inferred from this helper
	return presence ~= nil and presence.userPresenceType == PresenceType.InGame and presence.universeId ~= ""
end

local function useInExperienceGameJoinCardViewModel(data)
	local userId = data.userId
	local onJoin = data.onJoin
	local onClose = data.onClose

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local presence = presenceStore.GetPresenceByUserId(userId)
			local presence2 = presence.data(p)
			return {
				presence = presence2,
				isLoading = presence2 == nil and presence.status(p) == DataStatus.NotReady,
			}
		end)
	end, { userId })
	local signalState = SignalsReact.useSignalState(computed)
	local presence = signalState.presence
	local inGame = isInGame(presence) -- inferred equivalent call
	local namesByUserIds = React.useMemo(function()
		return userProfileStore.fetchNamesByUserIds({ userId })
	end, { userId })
	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			local result = namesByUserIds(p)
			local v = result and result.data and result.data[1]
			local combinedName = if v and v.names then v.names.getCombinedName(p) else ""
			return {
				name = combinedName,
				isLoading = combinedName == "" and result ~= nil and result.status == "fetching",
			}
		end)
	end, { namesByUserIds })
	local signalState2 = SignalsReact.useSignalState(computed2)

	local state, setState = React.useState(nil)
	React.useEffect(function()
		if inGame then
			setState(presence)
		end
	end, { presence, inGame })

	local v = if inGame then presence else state
	local universeId = if v then v.universeId else ""
	local rootPlaceId = if v and v.rootPlaceId ~= "" then v.rootPlaceId else nil

	local experienceBannerImage = useExperienceBannerImage(universeId, rootPlaceId)
	local rbxThumb
	if universeId ~= "" then
		rbxThumb = getRbxThumb(ThumbnailType.GameIcon, universeId, ThumbnailSize.Medium)
	end

	local result = React.useMemo(function()
		if not inGame or presence == nil then
			return nil
		end
		return {
			userId = userId,
			placeId = presence.placeId,
			rootPlaceId = presence.rootPlaceId,
			universeId = presence.universeId,
		}
	end, { userId, presence, inGame })

	local ref = React.useRef(false)
	local callback = React.useCallback(function()
		if ref.current or result == nil then
			return
		end
		ref.current = true
		onJoin(result)
		onClose()
	end, { result, onJoin, onClose })

	local localization = useLocalization({ join = TextKeys[userCtaAction.JoinExperience] })

	local isLoading = signalState.isLoading or signalState2.isLoading

	local actions = {
		{
			id = userCtaAction.JoinExperience,
			text = localization.join,
			variant = ButtonVariant.Emphasis,
			inputSize = InputSize.Medium,
			width = UDim.new(1, 0),
			isLoading = isLoading,
			isDisabled = not inGame,
			keepOpenOnActivate = true,

			onActivated = callback,
		},
	}

	return {
		onClose = onClose,
		onJoin = callback,
		onViewProfile = nil,
		onViewExperienceDetails = nil,
		userId = userId,
		universeId = universeId,
		playerName = signalState2.name,
		experienceName = if v then v.lastLocation else "",
		bannerImageUrl = experienceBannerImage.url,
		thumbnailImageUrl = rbxThumb,
		onChat = noop,
		canUsePlatformChat = false,
		isLoading = isLoading,
		isInExperience = inGame,
		ageCheckRequired = false,
		actions = actions,
		areActionsLoading = false,
		disableAppTelemetry = true,
	}
end

return useInExperienceGameJoinCardViewModel