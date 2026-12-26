local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UserProfiles = require(parent.UserProfiles)

local AccessoryType = Foundation.Enums.AccessoryType
local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local List = Foundation.List
local Orientation = Foundation.Enums.Orientation

local UserProfileStore = UserProfiles.Stores.UserProfileStore

local function CallDetailsDialog(props)
	local computed = React.useMemo(function()
		local namesByUserIds = UserProfileStore.get().fetchNamesByUserIds(props.participantIds)
		return Signals.createComputed(function(p)
			local combinedNamesByUserId = {}
			local result = namesByUserIds(p)
			for _, v in result.data do
				combinedNamesByUserId[v.userId] = v.names.getCombinedName(p)
			end
			return combinedNamesByUserId
		end)
	end, { props.participantIds })
	local signalState = SignalsReact.useSignalState(computed)

	local children = {}
	for layoutOrder, userId in props.participantIds do
		children[userId] = React.createElement(List.Item, {
			LayoutOrder = layoutOrder,
			leading = {
				type = AccessoryType.Avatar,
				userId = tonumber(userId),
			},
			title = signalState[userId],
		})
	end

	local entry = signalState[props.participantIds[1]]

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		hasBackdrop = true,
		onClose = props.onClose,
	}, {
		Title = React.createElement(Dialog.Title, {
			text = if props.isIncoming and entry ~= nil then `{entry} is calling you` else "Call details",
		}),
		Content = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				Participants = React.createElement(List.Root, {
					hasDivider = false,
					isContained = { isContained = false, hasMargin = false },
				}, children),
			}
		),
		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			orientation = Orientation.Vertical,
			actions = if props.isIncoming
				then {
					{
						text = "Accept",
						variant = ButtonVariant.Emphasis,
						onActivated = props.onAccept,
					},
					{
						text = "Decline",
						variant = ButtonVariant.Standard,
						onActivated = props.onDecline,
					},
				}
				else {
					{
						text = "Call",
						variant = ButtonVariant.Emphasis,
						onActivated = props.onCall,
					},
				},
		}),
	})
end

return CallDetailsDialog