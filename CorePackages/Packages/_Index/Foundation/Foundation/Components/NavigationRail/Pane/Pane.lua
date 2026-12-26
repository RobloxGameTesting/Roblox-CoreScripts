local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Divider = require(Foundation.Components.Divider)
local Icon = require(Foundation.Components.Icon)
local Orientation = require(Foundation.Enums.Orientation)
local PaneGroup = require(script.Parent.PaneGroup)
local PaneTypes = require(script.Parent.PaneTypes)
local ScrollView = require(Foundation.Components.ScrollView)
local StableFadeHost = require(script.Parent.Parent.StableFadeHost)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local usePaneVariants = require(script.Parent.usePaneVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local icon = BuilderIcons.Icon

local function Pane(props)
	local tokens = useTokens()

	local paneVariants = usePaneVariants(tokens, false)
	local pane = props.pane

	local ref = React.useRef(pane)
	ref.current = pane

	local onItemActivated = React.useCallback(function(p)
		if p.onActivated ~= nil then
			p.onActivated()
		elseif ref.current.onActivated ~= nil then
			ref.current.onActivated(p.id)
		end
	end, {})

	local onToggled = React.useCallback(function(p, flag: boolean)
		ref.current.onExpandedGroupChanged(p, flag)
	end, {})

	local id
	local hasText = false
	if pane.activeItemId ~= nil then
		for _, group in pane.groups do
			for _, item in group.items do
				if item.id == pane.activeItemId then
					id = group.id
					hasText = group.text ~= nil
					break
				end
			end
			if id ~= nil then
				break
			end
		end
	end

	React.useEffect(function()
		if id == nil or not hasText then
			return
		end
		local current = ref.current
		if current.expandedGroups[id] ~= true then
			current.onExpandedGroupChanged(id, true)
		end
	end, { id, hasText, pane.activeItemId })

	local transparency = React.useMemo(function()
		return props.openProgress:map(function(value: number)
			return 1 - value
		end)
	end, { props.openProgress })

	local children = {}
	for layoutOrder, group in pane.groups do
		children[tostring(group.id)] = React.createElement(PaneGroup, {
			activeItemId = if group.id == id then pane.activeItemId else nil,
			group = group,
			hasPaneAction = pane.onActivated ~= nil,
			isExpanded = pane.expandedGroups[group.id] == true,
			LayoutOrder = layoutOrder,
			onItemActivated = onItemActivated,
			onToggled = onToggled,
			railTestId = props.railTestId,
			testId = `{props.testId}--group-{group.id}`,
		})
	end

	return React.createElement(View, {
		Position = props.Position,
		Size = UDim2.new(0, props.width, 1, 0),
		testId = props.testId,
		Visible = pane.isOpen or props.isAnimating,
	}, {
		Separator = React.createElement(Divider, {
			orientation = Orientation.Vertical,
			testId = `{props.testId}--separator`,
			ZIndex = paneVariants.separator.ZIndex,
		}),
		FadingContent = React.createElement(StableFadeHost, {
			contentSize = Enum.AutomaticSize.None,
			isFading = props.isAnimating,
			tag = paneVariants.fadingContent.tag,
			transparency = transparency,
		}, {
			Content = React.createElement(View, { tag = paneVariants.content.tag }, {
				Header = React.createElement(View, {
					LayoutOrder = 1,
					tag = paneVariants.header.tag,
					testId = `{props.testId}--header`,
				}, {
					Content = React.createElement(View, { tag = paneVariants.headerContent.tag }, {
						Back = React.createElement(View, {
							onActivated = function()
								ref.current.onClose()
							end,
							tag = paneVariants.backRow.tag,
							testId = `{props.testId}--back`,
						}, {
							Leading = React.createElement(View, {
								LayoutOrder = 1,
								tag = paneVariants.backLeading.tag,
							}, {
								Icon = React.createElement(Icon, {
									LayoutOrder = 1,
									name = icon.ChevronLargeLeft,
								}),
							}),
							Text = React.createElement(Text, {
								LayoutOrder = 2,
								tag = paneVariants.backText.tag,
								testId = `{props.testId}--label`,
								Text = pane.text,
							}),
						}),
					}),
					HeaderDivider = React.createElement(View, {
						tag = paneVariants.headerDivider.tag,
					}, {
						Line = React.createElement(Divider, {}),
					}),
				}),
				Body = React.createElement(ScrollView, {
					LayoutOrder = 2,
					scroll = {
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.fromScale(1, 0),
						ScrollingDirection = Enum.ScrollingDirection.Y,
					},
					selection = { Selectable = false },
					tag = paneVariants.body.tag,
					testId = `{props.testId}--body`,
				}, {
					List = React.createElement(View, { tag = paneVariants.list.tag }, children),
				}),
			}),
		}),
	})
end

return React.memo(Pane)