local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)
local UserTile = require(parent.UserTile)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens
local userTile = UserTile.UserTile
local LayoutMode = UserTile.LayoutMode

local FFlagShareSheetDesktopReadiness = require(ShareSheet.Flags.FFlagShareSheetDesktopReadiness)

local function AnimatedIcon(props)
	local tokens = useTokens()
	local reducedMotion = usePreferences().reducedMotion
	local result = React.useMemo(function()
		return {
			compressed = Motion.createState(
				{ scale = 0.75 },
				{
					default = Motion.transition({ duration = 0 }),
				}
			),
			rest = Motion.createState(
				{ scale = 1 },
				{
					default = Motion.transition({
						duration = if reducedMotion then 0 else tokens.Time.Time_300,
						easingStyle = tokens.Ease.ExpressiveOut,
					}),
				}
			),
		}
	end, { reducedMotion, tokens })
	local motion, fn = Motion.useMotion(result.rest)

	React.useEffect(function()
		if not props.shouldAnimate then
			return
		end

		fn(result.compressed, {
			onAnimationComplete = function(p)
				if p == true then
					fn(result.rest)
				end
			end,
		})
	end, { fn, props.shouldAnimate, result })

	return React.createElement(View, {
		scale = motion.scale,
		tag = "auto-xy",
	}, {
		Icon = React.createElement(Icon, {
			name = props.icon,
			size = IconSize.Large,
		}),
	})
end

local function ShareSheetItemView(props)
	local tokens = useTokens()
	local udim = if FFlagShareSheetDesktopReadiness then UDim2.fromOffset(props.width, props.width) else nil

	return React.createElement(View, {
		tag = {
			["col align-x-center gap-small auto-y"] = true,
			["size-1700-0"] = not FFlagShareSheetDesktopReadiness,
		},
		Size = if FFlagShareSheetDesktopReadiness then UDim2.fromOffset(props.width, 0) else nil,
		LayoutOrder = props.LayoutOrder,
		testId = "share-sheet-item-view",
	}, {
		Content = if props.primaryUserId
			then React.createElement(View, {
				tag = { ["size-full-1700"] = not FFlagShareSheetDesktopReadiness },
				Size = udim,
				LayoutOrder = 1,
				testId = props.secondUserId and "share-sheet-item-avatar-pile" or "share-sheet-item-avatar",
			}, {
				Tile = React.createElement(userTile, {
					userId = props.primaryUserId,
					facePileSecondUserId = props.secondUserId,
					layoutMode = LayoutMode.compact,
					userPresenceType = props.userPresence,
					onActivated = props.onActivated,
					selectable = true,
				}),
				SelectionIndicator = if props.isSelected
					then React.createElement(Icon, {
						name = IconName.CircleCheck,
						size = IconSize.Small,
						variant = IconVariant.Filled,
						style = tokens.Color.System.Contrast,
						Position = UDim2.fromScale(0.8536, 0.1464),
						AnchorPoint = Vector2.new(0.5, 0.5),
						ZIndex = 4,
						testId = "share-sheet-item-selection-indicator",
					})
					else nil,
			})
			else React.createElement(View, {
				tag = {
					["align-x-center align-y-center radius-circle bg-shift-300"] = true,
					["size-full-1700"] = not FFlagShareSheetDesktopReadiness,
				},
				Size = udim,
				LayoutOrder = 1,
				testId = "share-sheet-item",
				onActivated = props.onActivated,
				selection = { Selectable = true },
			}, {
				IconContent = React.createElement(AnimatedIcon, {
					icon = props.icon,
					shouldAnimate = props.shouldAnimate,
				}),
			}),
		Label = React.createElement(Text, {
			tag = "size-full-0 auto-y text-body-small text-align-x-center content-default",
			Text = props.label,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 2,
		}),
	})
end

return ShareSheetItemView