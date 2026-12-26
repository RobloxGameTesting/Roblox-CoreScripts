local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Divider = Foundation.Divider
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local Orientation = Foundation.Enums.Orientation
local useTokens = Foundation.Hooks.useTokens

local isSplitPaneEducationalTourGuiObjectVisible = require(script.Parent.isSplitPaneEducationalTourGuiObjectVisible)
local useTrackedRect = require(script.Parent.useTrackedRect)
local getSplitPaneEducationalTourStore = require(script.Parent.Parent.Stores.getSplitPaneEducationalTourStore)

local function isVisibleAndLaidOut(collapsedExpandButtonInstance): boolean -- 1 equivalent call inferred from this helper
	if not isSplitPaneEducationalTourGuiObjectVisible(collapsedExpandButtonInstance) then
		return false
	end
	local parent = collapsedExpandButtonInstance.Parent
	return parent ~= nil and parent:IsA("GuiObject") and parent.AbsoluteSize.X > 0 and parent.AbsoluteSize.Y > 0
end

local function SplitPaneEducationalTourCollapsedControl()
	local collapsedExpandButtonInstance, setCollapsedExpandButtonInstance = React.useState(nil)
	local collapsedExpandButtonRect = useTrackedRect(collapsedExpandButtonInstance)
	local splitPaneEducationalTourStore = getSplitPaneEducationalTourStore(false)

	React.useLayoutEffect(function()
		if collapsedExpandButtonInstance == nil then
			return
		end

		return function()
			if splitPaneEducationalTourStore.getCollapsedExpandButtonInstance(false) == collapsedExpandButtonInstance then
				splitPaneEducationalTourStore.setCollapsedExpandButtonRect(nil)
				splitPaneEducationalTourStore.setCollapsedExpandButtonInstance(nil)
			end
		end
	end, { collapsedExpandButtonInstance, splitPaneEducationalTourStore })

	React.useLayoutEffect(function()
		if collapsedExpandButtonInstance == nil then
			return
		end
		if not isVisibleAndLaidOut(collapsedExpandButtonInstance) or collapsedExpandButtonRect == nil then -- inferred equivalent call
			if splitPaneEducationalTourStore.getCollapsedExpandButtonInstance(false) == collapsedExpandButtonInstance then
				splitPaneEducationalTourStore.setCollapsedExpandButtonRect(nil)
			end
			return
		end
		splitPaneEducationalTourStore.setCollapsedExpandButtonInstance(collapsedExpandButtonInstance)
		splitPaneEducationalTourStore.setCollapsedExpandButtonRect(collapsedExpandButtonRect)
	end, { collapsedExpandButtonInstance, collapsedExpandButtonRect, splitPaneEducationalTourStore })

	local tokens = useTokens()
	local actionUtility = tokens.Color.ActionUtility

	return React.createElement(
		View,
		{ tag = "row align-y-center size-0-full auto-x padding-left-xsmall" },
		{
			DividerContainer = React.createElement(
				View,
				{ tag = "size-0-600 auto-x", LayoutOrder = 1 },
				{
					Divider = React.createElement(Divider, { orientation = Orientation.Vertical }),
				}
			),
			ButtonSlot = React.createElement(
				View,
				{ tag = "size-1000-1000 padding-left-xsmall", LayoutOrder = 2 },
				{
					Button = React.createElement(
						View,
						{
							ref = setCollapsedExpandButtonInstance,
							tag = "row align-x-center align-y-center",
							Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
							padding = UDim.new(0, tokens.Size.Size_250),
							cornerRadius = UDim.new(0, tokens.Radius.Medium),
							backgroundStyle = actionUtility.Background,
							stroke = if actionUtility.Border ~= nil
								then {
									Color = actionUtility.Border.Color3,
									Transparency = actionUtility.Border.Transparency,
								}
								else nil,
							testId = "split-pane-educational-tour--expand",
						},
						{
							Icon = React.createElement(Icon, {
								name = IconName.RectangleRightPaneChevronLeft,
								size = tokens.Size.Size_600,
								style = actionUtility.Foreground,
								LayoutOrder = 1,
							}),
						}
					),
				}
			),
		}
	)
end

return SplitPaneEducationalTourCollapsedControl