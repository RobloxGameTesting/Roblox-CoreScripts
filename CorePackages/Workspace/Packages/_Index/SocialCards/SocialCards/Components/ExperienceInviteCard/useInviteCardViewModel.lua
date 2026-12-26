local parent = script.Parent
local socialCards = parent:FindFirstAncestor("SocialCards")
local socialCardsParent = socialCards.Parent

local React = require(socialCardsParent.React)
local Signals = require(socialCardsParent.Signals)
local SignalsReact = require(socialCardsParent.SignalsReact)
local DataHydrationUtils = require(socialCardsParent.DataHydration.DataHydrationUtils)
local GameGetGameInfoStore = require(socialCardsParent.DataHydration.GameGetGameInfoStore)
local GameGetPlayabilityStore = require(socialCardsParent.DataHydration.GameGetPlayabilityStore)
local Localization = require(socialCardsParent.Localization)
local trim = require(socialCardsParent.LuauPolyfill).String.trim

local FFlagExperienceInviteCardFollowInviter = require(socialCards.Flags.FFlagExperienceInviteCardFollowInviter)
local InviteTypes = require(parent.InviteTypes)
local withFollowInviterParams = require(parent.withFollowInviterParams)
local joinInvite = require(parent.joinInvite)
local resolveInviteLink = require(parent.resolveInviteLink)

local InviteCardStatus = InviteTypes.InviteCardStatus
local useLocalization = Localization.Hooks.useLocalization
local useSignalBinding = SignalsReact.useSignalBinding
local useSignalState = SignalsReact.useSignalState

local function getFirstLine(description: string?) -- 1 equivalent call inferred from this helper
	if description == nil then
		return ""
	end
	return trim(string.match(trim(description), "^[^\r\n]*") or "")
end

local function isSameExperience(a, b): boolean
	return a.status == b.status
		and a.name == b.name
		and a.description == b.description
		and a.rootPlaceId == b.rootPlaceId
end

local function isSamePlayability(a, b): boolean
	return a.isPlayable == b.isPlayable and a.isLoading == b.isLoading
end

local function isPartialEntry(entry): boolean -- 2 equivalent calls inferred from this helper
	return entry ~= nil and entry.rootPlaceId == nil and not entry.isUnavailable
end

local function createGetters(callback)
	local computed = Signals.createComputed(function(p)
		return callback(p).universeId
	end)
	local set = {}

	local computed2 = Signals.createComputed(function(p)
		local result = computed(p)
		local fetchGameInfo = GameGetGameInfoStore(p).getAndFetchGameInfo(result, function(p): boolean
			if isPartialEntry(p) and not set[result] then -- inferred equivalent call
				set[result] = true
				return true
			end
			return false
		end)
		local data = fetchGameInfo.data(p)
		if data and not data.isUnavailable and data.rootPlaceId then
			return {
				status = InviteCardStatus.Ready,
				name = data.name or "",
				description = getFirstLine(data.description), -- inferred equivalent call
				rootPlaceId = data.rootPlaceId,
			}
		end

		local status = fetchGameInfo.status(p)
		local v
		if data == nil then
			v = status == "NotReady"
		else
			v = isPartialEntry(data) and status ~= "Failed" -- inferred equivalent call
		end
		return {
			status = if v then InviteCardStatus.Loading else InviteCardStatus.Unavailable,
			name = "",
			description = "",
		}
	end, isSameExperience)

	local computed3 = Signals.createComputed(function(p)
		local fetchPlayability = GameGetPlayabilityStore(p).getAndFetchPlayability(computed(p))
		local data = fetchPlayability.data(p)
		return {
			isPlayable = data ~= nil and data.isPlayable,
			isLoading = data == nil and fetchPlayability.status(p) == "NotReady",
		}
	end, isSamePlayability)

	return {
		universeId = computed,
		experience = computed2,
		status = Signals.createComputed(function(p)
			local result = computed2(p)
			local isLoading = computed3(p).isLoading
			if result.status == InviteCardStatus.Ready and isLoading then
				return InviteCardStatus.Loading
			end
			return result.status
		end),
		canJoin = Signals.createComputed(function(p)
			return computed3(p).isPlayable
		end),
	}
end

local function useInviteCardViewModel(callback, conversationId: string?)
	local localization = useLocalization({
		unavailable = "Feature.Chat.Label.Unavailable",
		join = "Common.VisitGame.Label.Play",
	})
	local getters = React.useMemo(function()
		return createGetters(callback)
	end, { callback })
	local ref = React.useRef(false)

	local result = React.useMemo(function()
		return {
			thumbnail = Signals.createComputed(function(p)
				return string.format("rbxthumb://type=GameIcon&id=%s&w=512&h=512", getters.universeId(p))
			end),
			title = Signals.createComputed(function(p)
				local experience = getters.experience(p)
				if experience.status == InviteCardStatus.Unavailable then
					return localization.unavailable
				end
				return experience.name
			end),
			description = Signals.createComputed(function(p)
				return getters.experience(p).description
			end),
		}
	end, { getters, localization.unavailable })

	local status = useSignalState(getters.status)
	local signalState = useSignalState(getters.canJoin)
	local thumbnail = useSignalBinding(result.thumbnail)
	local title = useSignalBinding(result.title)
	local description = useSignalBinding(result.description)

	local callback2 = React.useCallback(function()
		local rootPlaceId = getters.experience(false).rootPlaceId
		if rootPlaceId == nil or ref.current then
			return
		end
		local result = callback(false)
		local v = {
			universeId = result.universeId,
			rootPlaceId = rootPlaceId,
			conversationId = conversationId,
		}
		local function join(p) -- 2 equivalent calls inferred from this helper
			if FFlagExperienceInviteCardFollowInviter then
				local localPlayerUserId = DataHydrationUtils.getLocalPlayerUserId()

				p = withFollowInviterParams(
					p,
					result.actorId,
					if localPlayerUserId then tostring(localPlayerUserId) else nil
				)
			end
			joinInvite(p, v)
		end
		if result.shareLinkId == nil then
			join({ placeId = rootPlaceId }) -- inferred equivalent call
			return
		end
		ref.current = true
		local v2 = { universeId = result.universeId, rootPlaceId = rootPlaceId }
		resolveInviteLink(result.shareLinkId, v2):andThen(function(p)
			ref.current = false
			join(p or { placeId = rootPlaceId }) -- inferred equivalent call
		end)
	end, { callback, getters, conversationId })

	return {
		status = status,
		thumbnail = thumbnail,
		title = title,
		description = description,
		joinText = localization.join,
		onJoin = if signalState then callback2 else nil,
	}
end

return useInviteCardViewModel