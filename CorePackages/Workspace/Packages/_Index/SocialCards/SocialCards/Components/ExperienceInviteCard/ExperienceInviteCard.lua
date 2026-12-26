local parent = script.Parent
local socialCards = parent:FindFirstAncestor("SocialCards")
local socialCardsParent = socialCards.Parent

local Localization = require(socialCardsParent.Localization)
local React = require(socialCardsParent.React)
local Signals = require(socialCardsParent.Signals)

local InviteCardView = require(parent.InviteCardView)
local InviteTypes = require(parent.InviteTypes)
local parseExperienceInvite = require(parent.parseExperienceInvite)
local useInviteCardViewModel = require(parent.useInviteCardViewModel)
local useJoinConfirmation = require(parent.useJoinConfirmation)
local FFlagExperienceInviteJoinConfirmation = require(socialCards.Flags.FFlagExperienceInviteJoinConfirmation)

local useLocalization = Localization.Hooks.useLocalization

local function ConnectedInviteCard(props)
	local universeId = props.universeId
	local actorId = props.actorId
	local shareLinkId = props.shareLinkId
	local signal = React.useMemo(function()
		return (Signals.createSignal({ universeId = universeId, actorId = actorId, shareLinkId = shareLinkId }))
	end, { universeId, actorId, shareLinkId })
	local inviteCardViewModel = useInviteCardViewModel(signal, props.conversationId)

	local joinConfirmation
	if FFlagExperienceInviteJoinConfirmation then
		joinConfirmation = useJoinConfirmation(
			if inviteCardViewModel.status == InviteTypes.InviteCardStatus.Ready then inviteCardViewModel.onJoin else nil,
			props
		)
	end

	if joinConfirmation == nil then
		return React.createElement(InviteCardView, inviteCardViewModel)
	end

	local clone = table.clone(inviteCardViewModel)
	clone.onJoin = joinConfirmation.onJoin
	return React.createElement(React.Fragment, nil, {
		Card = React.createElement(InviteCardView, clone),
		JoinConfirmation = joinConfirmation.dialog,
	})
end

local function UnavailableInviteCard()
	local localization = useLocalization({
		unavailable = "Feature.Chat.Label.Unavailable",
		join = "Common.VisitGame.Label.Play",
	})
	local result = React.useMemo(function()
		return {
			thumbnail = React.createBinding(""),
			title = React.createBinding(localization.unavailable),
			description = React.createBinding(""),
		}
	end, { localization.unavailable })
	return React.createElement(InviteCardView, {
		status = InviteTypes.InviteCardStatus.Unavailable,
		thumbnail = result.thumbnail,
		title = result.title,
		description = result.description,
		joinText = localization.join,
	})
end

local function ExperienceInviteCard(props)
	local experienceInvite = parseExperienceInvite(props)
	if experienceInvite == nil then
		return React.createElement(UnavailableInviteCard)
	end
	return React.createElement(ConnectedInviteCard, {
		universeId = experienceInvite.universeId,
		actorId = experienceInvite.actorId,
		shareLinkId = experienceInvite.shareLinkId,
		conversationId = props.conversationId,
	})
end

return ExperienceInviteCard