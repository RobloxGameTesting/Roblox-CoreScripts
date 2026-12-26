local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Components = Foundation.Components
local Checkbox = require(Components.Checkbox)
local Divider = require(Components.Divider)
local Icon = require(Components.Icon)
local InputSize = require(Foundation.Enums.InputSize)
local LineClamp = require(Foundation.Enums.LineClamp)
local ListItemInputType = require(Foundation.Enums.ListItemInputType)
local RadioGroup = require(Components.RadioGroup)
local Text = require(Components.Text)
local Toggle = require(Components.Toggle)
local Types = require(Foundation.Components.Types)
local View = require(Components.View)
local devAssert = require(Foundation.Utility.devAssert)
local escapeRichText = require(Foundation.Utility.escapeRichText)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)

local useListItemVariants = require(script.Parent.useListItemVariants)

local ListAccessory = require(script.Parent.ListAccessory)
local useListAccessoryVariants = require(script.Parent.useListAccessoryVariants)

local useList = require(script.Parent.Parent.useList)

local keys = {
	[InputSize.XSmall] = "gap-xxsmall",
	[InputSize.Small] = "gap-xxsmall",
	[InputSize.Medium] = "gap-xsmall",
	[InputSize.Large] = "gap-xsmall",
}

local v = {}

local function ListItem(p, ref)
	local result = withDefaults(p, v)
	local hasOnActivated = result.onActivated ~= nil
	local hasOnActivated2 = typeof(result.input) == "table" and result.input.onActivated ~= nil
	devAssert(
		not (hasOnActivated and hasOnActivated2),
		"ListItem: set `onActivated` on the item or on `input`, not both."
	)

	local list = useList()
	local size = list.size or InputSize.Medium

	local tokens = useTokens()

	local isOneLine = result.lineClamp ~= nil and result.lineClamp.description == LineClamp.OneLine
	local listItemVariants = useListItemVariants(tokens, size, isOneLine)
	local listAccessoryVariants = useListAccessoryVariants(tokens, size, "Icon")

	local key = keys[size]
	local hasOnActivated3 = typeof(result.onActivated) == "table" and result.onActivated.onActivated ~= nil

	local onActivated = React.useMemo(function()
		if hasOnActivated3 then
			return result.onActivated.onActivated
		elseif result.onActivated ~= nil then
			return result.onActivated
		end
		return nil
	end, { result.onActivated, hasOnActivated3 })

	local result2 = React.useMemo(function()
		if result.input ~= nil then
			if typeof(result.input) == "table" then
				local input = result.input
				return { type = input.type, isChecked = input.isChecked, onActivated = input.onActivated }
			end
			return { type = result.input }
		elseif hasOnActivated3 then
			local onActivated = result.onActivated
			return { type = onActivated.inputType or ListItemInputType.Chevron, isChecked = onActivated.isChecked }
		elseif result.onActivated ~= nil then
			return { type = ListItemInputType.Chevron }
		end
		return nil
	end, { result.onActivated, result.input, hasOnActivated3 })

	local title = React.useMemo(function()
		if typeof(result.title) == "string" then
			return result.title
		elseif typeof(result.title) == "table" then
			return result.title.title
		end
		return nil
	end, { result.title })

	local metadata = React.useMemo(function()
		if typeof(result.title) == "table" then
			return if result.title.title ~= nil then result.title.metadata else nil
		end
		return nil
	end, { result.title })

	local text = React.useMemo(function()
		return title and string.gsub(title, "%s+", "-") or ""
	end, { title })
	result.testId = if result.testId then result.testId else `{list.testId}--item-{text}`

	local flag = result2 ~= nil and result2.type ~= ListItemInputType.None
	local kind = if result2 then result2.type else nil
	local isChecked = if result2 then result2.isChecked else nil

	local onActivated2 = React.useCallback(function(flag: boolean)
		if result2 and result2.onActivated then
			result2.onActivated(flag)
		elseif onActivated then
			onActivated()
		end
	end, { result2, onActivated })

	local onValueChanged = React.useCallback(function(kind: string)
		onActivated2(kind == "radio")
	end, { onActivated2 })

	local createElement = React.createElement
	local props = {
		tag = "col size-full-0 auto-y",
		LayoutOrder = result.LayoutOrder,
		ref = ref,
	}
	local reactCreateElement = React.createElement
	local small

	if list.isContained then
		small = tokens.Padding.Small
	else
		small = {
			left = UDim.new(0, if list.hasMargin then tokens.Padding.Small else -tokens.Padding.Small),
			right = UDim.new(0, if list.hasMargin then tokens.Padding.Small else -tokens.Padding.Small),
		}
	end

	local props2 = {
		padding = small, tag = "size-full-0 auto-y padding-y-xsmall", LayoutOrder = 1,
	}
	local children = {
		HoverWrapper = reactCreateElement(View, props2, {
			ListItemContainer = React.createElement(View, {
				onActivated = onActivated,
				onSecondaryActivated = result.onSecondaryActivated,
				tag = {
					["size-full-0 auto-y radius-medium"] = true,
					["margin-x-small"] = list.hasMargin,
					["padding-x-small"] = not list.hasMargin,
				},
			}, {
				ListItem = React.createElement(View, {
					testId = result.testId,
					tag = "row align-y-center gap-medium size-full-0 auto-y padding-y-small radius-medium",
				}, {
					LeadingContainer = if result.leading
						then React.createElement(ListAccessory, {
							config = result.leading,
							size = size,
							testId = `{result.testId}--leading-accessory`,
							LayoutOrder = 0,
						})
						else nil,

					Content = React.createElement(
						View,
						{
							tag = "row flex-between align-x-center align-y-center fill gap-medium auto-y",
							LayoutOrder = 1,
						},
						{
							TextContainer = React.createElement(View, {
								tag = {
									["col fill auto-y padding-y-xsmall"] = true,
									[key] = true,
								},
								LayoutOrder = 1,
							}, {
								TitleContainer = if title
									then React.createElement(View, {
										tag = {
											["col auto-xy"] = true,
											["gap-xsmall"] = false,
										},
										LayoutOrder = 0,
									}, {
										Title = if title
											then React.createElement(Text, {
												Text = escapeRichText(title),
												RichText = true,
												tag = listItemVariants.title.tag,
												LayoutOrder = 0,
											})
											else nil,

										Metadata = if metadata
											then React.createElement(Text, {
												Text = metadata,
												RichText = true,
												tag = listItemVariants.metadata.tag,
												LayoutOrder = 1,
											})
											else nil,
									})
									else nil,

								Description = result.description and React.createElement(Text, {
									Text = result.description,
									testId = `{result.testId}--description`,
									RichText = true,
									tag = listItemVariants.description.tag,
									LayoutOrder = 1,
								}),
							}),
							TrailingContainer = if result.trailing
								then React.createElement(
									View,
									{ tag = "align-x-center align-y-center auto-xy", LayoutOrder = 2 },
									result.trailing
								)
								else nil,

							ActivatedIconContainer = if flag
								then React.createElement(
									View,
									{ tag = "align-x-center align-y-center auto-xy", LayoutOrder = 3 },
									{
										ActivatedIcon = if kind == nil or kind == ListItemInputType.Chevron
											then React.createElement(Icon, {
												name = BuilderIcons.Icon.ChevronLargeRight,
												size = listItemVariants.icon.size,
												testId = `{result.testId}--activated-icon`,
											})
											elseif kind == ListItemInputType.Radio then React.createElement(
												RadioGroup.Root,
												{
													value = isChecked and "radio" or "",
													onValueChanged = onValueChanged,
													Selectable = false,
												},
												React.createElement(RadioGroup.Item, {
													value = "radio",
													label = "",
													size = size,
												})
											)
											else React.createElement(
												if kind == ListItemInputType.Checkbox then Checkbox else Toggle,
												{
													label = "",
													onActivated = onActivated2,
													isChecked = isChecked,
													size = size,
													Selectable = false,
												}
											),
									}
								)
								else nil,
						}
					),
				}),
			}),
		}),

		Divider = if list.hasDivider and result.LayoutOrder ~= list.lastLayoutOrder
			then (if list.isInset then React.createElement(
				View,
				{ tag = "row size-full-0 auto-y", LayoutOrder = 2 },
				{
					LeadingSpacer = React.createElement(View, {
						Size = UDim2.fromOffset(
							(if list.hasMargin then tokens.Padding.Small + tokens.Margin.Small else 0)
								+ (if result.leading then listAccessoryVariants.container.Size.X.Offset + tokens.Gap.Medium else 0),
							0
						),
						LayoutOrder = 0,
					}),
					DividerLine = React.createElement(
						View,
						{ tag = "fill auto-y", LayoutOrder = 1 },
						React.createElement(Divider)
					),
				}
			) else React.createElement(Divider, { LayoutOrder = 2 }))
			else nil,
	}
	return createElement(View, props, children)
end

return React.memo(React.forwardRef(ListItem))