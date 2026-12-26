local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local createNextOrder = require(parent.ReactUtils).createNextOrder
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ShareSheetItemContainer = require(script.Parent.ShareSheetItemContainer)
local ShareSheetRow = require(script.Parent.ShareSheetRow)
local getShareSheetRowLayout = require(script.Parent.getShareSheetRowLayout)

local FFlagShareSheetDesktopReadiness = require(ShareSheet.Flags.FFlagShareSheetDesktopReadiness)

local RecipientSource = require(ShareSheet.Recipients.RecipientSource)
local ShareSheetTelemetry = require(ShareSheet.telemetry.ShareSheetTelemetry)
local copyLink = require(ShareSheet.copyLink)
local shareLink = require(ShareSheet.shareLink)

local IconName = Foundation.Enums.IconName
local View = Foundation.View

local function ShareSheetActionRow(props)
	local shouldAnimate, setShouldAnimate = React.useState(false)
	local ref = React.useRef(nil)
	local localization = useLocalization({
		copied = "Feature.UniversalShareSheet.Action.CopiedLink",
		copyLink = "Feature.SocialShare.Action.CopyLink",
		share = "Feature.SocialShare.Action.Share",
	})
	local callback = React.useCallback(function()
		setShouldAnimate(true)
		if ref.current then
			task.cancel(ref.current)
		end
		ref.current = task.delay(2, function()
			ref.current = nil
			setShouldAnimate(false)
		end)
	end, {})
	local onActivated = React.useCallback(
		function()
			copyLink({
				context = props.context,
				url = props.url,
			})
			callback()
			ShareSheetTelemetry.logInteraction({
				context = props.context,
				recipientSource = props.recipientSource,
				telemetryId = props.telemetryId or "",
				interactionType = ShareSheetTelemetry.InteractionType.CopyLink,
			})
		end,
		{
			props.context,
			props.recipientSource,
			props.telemetryId,
			props.url,
			callback,
		}
	)
	local onActivated2 = React.useCallback(function()
		shareLink({
			context = props.context,
			url = props.url,
		})
		ShareSheetTelemetry.logInteraction({
			context = props.context,
			recipientSource = props.recipientSource,
			telemetryId = props.telemetryId or "",
			interactionType = ShareSheetTelemetry.InteractionType.NativeShare,
		})
	end, { props.context, props.recipientSource, props.telemetryId, props.url })
	React.useEffect(function()
		return function()
			if ref.current then
				task.cancel(ref.current)
			end
		end
	end, {})

	local nextOrder = if FFlagShareSheetDesktopReadiness then createNextOrder() else nil
	local order = if FFlagShareSheetDesktopReadiness then nextOrder() else nil
	local order2 = if FFlagShareSheetDesktopReadiness then nextOrder() else nil
	local children = {
		CopyLink = React.createElement(ShareSheetItemContainer, {
			icon = if shouldAnimate then IconName.Check else IconName.ChainLink,
			label = if shouldAnimate then localization.copied else localization.copyLink,
			onActivated = onActivated,
			shouldAnimate = shouldAnimate,
			width = if FFlagShareSheetDesktopReadiness then props.rowLayout.getTileWidth(order) else nil,

			LayoutOrder = if FFlagShareSheetDesktopReadiness then order else 1,
		}),
		Share = if props.canShare
			then React.createElement(ShareSheetItemContainer, {
				icon = IconName.ArrowUpFromLandscapeRectangle,
				label = localization.share,
				onActivated = onActivated2,
				width = if FFlagShareSheetDesktopReadiness then props.rowLayout.getTileWidth(order2) else nil,

				LayoutOrder = if FFlagShareSheetDesktopReadiness then order2 else 2,
			})
			else nil,
	}

	if FFlagShareSheetDesktopReadiness then
		return (React.createElement(ShareSheetRow, {
			LayoutOrder = props.LayoutOrder,
			margin = props.rowLayout.margin,
			gap = props.rowLayout.gap,
			isScrollingEnabled = false,
		}, children))
	end
	return (React.createElement(
		View,
		{ tag = "row gap-medium size-full-0 auto-y" },
		children
	))
end

return ShareSheetActionRow