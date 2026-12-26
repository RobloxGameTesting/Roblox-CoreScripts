local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)
local RoactUtils = require(parent.RoactUtils)
local Cryo = require(parent.Cryo)

local DataHydration = require(parent.DataHydration)
local Game = DataHydration.Game
local SduiCoreSystem = require(parent.SduiCoreSystem)
local PlayerFeedback = require(parent.PlayerFeedback)
local CentralOverlay = require(parent.CentralOverlay)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SharedFlags = require(parent.SharedFlags)

local useTokens = Foundation.Hooks.useTokens
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local GamePlayerFeedbackPrompt = PlayerFeedback.GamePlayerFeedbackPrompt
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local SduiAssociatedItemsRow = require(ServerDrivenUi.Content.SduiAssociatedItemsRow)

local GetFFlagEdpPlayerFeedbackEnabled = SharedFlags.GetFFlagEdpPlayerFeedbackEnabled

local function ExperienceAssociatedItemsRow(props)
	local layoutOrder = props.layoutOrder
	local tokens = useTokens()
	local dispatch = useDispatch()

	local universeId = props.universeId

	local gameInfoStore = Game.getGameInfoStore(false)
	local signalState = SignalsReact.useSignalState(gameInfoStore.getAndFetchGameInfo(universeId).data)
	local rootPlaceId = signalState and signalState.rootPlaceId

	local votesStore = Game.getVotesStore(false)
	local signalState2 = SignalsReact.useSignalState(votesStore.getAndFetchUserVote(universeId).data)

	local callback = React.useCallback(function(p)
		if not rootPlaceId then
			return nil
		end
		local userVoteFeedbackMetadataStore = Game.getUserVoteFeedbackMetadataStore(p)
		return userVoteFeedbackMetadataStore.getUserVoteFeedbackMetadata(rootPlaceId).data(p)
	end, { rootPlaceId })
	local signalState3 = SignalsReact.useSignalState(callback)

	local canSubmitReview = GetFFlagEdpPlayerFeedbackEnabled() and signalState3 and signalState3.canSubmitReview

	local callback2 = React.useCallback(function()
		if rootPlaceId then
			local userVoteFeedbackMetadataStore = Game.getUserVoteFeedbackMetadataStore(false)
			userVoteFeedbackMetadataStore.clearItem(rootPlaceId)
		end
	end, { rootPlaceId })

	local onButtonClick = React.useCallback(
		function()
			if
				signalState3
				and signalState3.canSubmitReview
				and signalState2
				and (signalState2.userVote == true or signalState2.userVote == false)
			then
				local categoryTypes = {
					[true] = "Upvote",
					[false] = "Downvote",
				}
				local categories = signalState3.categories
				local category
				for _, category2 in categories do
					if category2.type == categoryTypes[signalState2.userVote] then
						category = category2
						break
					end
				end

				local playerFeedbackMetadata = {
					rootPlaceId = signalState3.rootPlaceId,
					canSubmitReview = signalState3.canSubmitReview,
					canSubmitComment = signalState3.canSubmitComment,
					categoryType = categoryTypes[signalState2.userVote],
					category = category,
					comment = signalState3.comment,
					metadata = signalState3.metadata,
				}
				dispatch(SetCentralOverlay(CentralOverlayType.GamePlayerFeedbackForm, {
					universeId = universeId,
					playerFeedbackMetadata = playerFeedbackMetadata,
					onSubmitted = callback2,
				}))
			end
		end,
		{
			signalState3,
			universeId,
			dispatch,
			signalState2,
			callback2,
		}
	)

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = layoutOrder,
	}, {
		MinHeightConstraint = React.createElement("UISizeConstraint", {
			MinSize = Vector2.new(0, tokens.Size.Size_700),
		}),
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, tokens.Padding.Small),
		}),
		ChipsRow = React.createElement(
			SduiAssociatedItemsRow,
			Cryo.Dictionary.join(props, {
				universeId = nil,
				layoutOrder = 1,
			})
		),
		FeedbackPrompt = if canSubmitReview and rootPlaceId
			then React.createElement(GamePlayerFeedbackPrompt, {
				placeId = rootPlaceId,
				onButtonClick = onButtonClick,
				onDimiss = callback2,
				LayoutOrder = 2,
			})
			else nil,
	})
end

return React.memo(ExperienceAssociatedItemsRow)