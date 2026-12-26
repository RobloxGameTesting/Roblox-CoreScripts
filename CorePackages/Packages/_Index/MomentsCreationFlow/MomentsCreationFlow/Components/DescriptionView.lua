local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local View = Foundation.View

local DescriptionUpdated = require(MomentsCreationFlow.Actions.DescriptionUpdated)

local useCallback = React.useCallback
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useDispatch = MomentsCommon.Hooks.useDispatch
local useSelector = MomentsCommon.Hooks.useSelector
local useState = React.useState
local useTokens = Foundation.Hooks.useTokens

local CreationFlowContext = require(MomentsCreationFlow.Context.CreationFlowContext)

local Constants = require(MomentsCreationFlow.Constants)
local CreationFlowLocalization = require(MomentsCreationFlow.Enums.CreationFlowLocalization)
local EventNames = require(MomentsCreationFlow.Analytics.EventNames)

local function DescriptionView(props)
	local dispatch = useDispatch()
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local creationFlow = React.useContext(CreationFlowContext)

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CreationFlow.description
	end)

	local text, setText = useState(result)

	local callback = useCallback(function()
		dispatch(DescriptionUpdated(text))
		creationFlow.fireEvent(EventNames.EditingFlowDescriptionEdited)
	end, { text })

	local callback2 = useCallback(function(guiObject)
		local text = guiObject.Text:gsub("[\r\n]+", " ")
		local result = utf8.len(text)
		if result ~= nil and result >= 140 then
			local result2 = utf8.offset(text, 141)
			local text2 = string.sub(text, 1, result2 - 1)
			setText(text2)
			guiObject.Text = text2
		else
			setText(text)
			guiObject.Text = text
		end
	end, {})

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "align-x-center auto-y size-full-0",
	}, {
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, tokens.Padding.Large),
			PaddingBottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.Large)),
			PaddingLeft = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.XLarge)),
			PaddingRight = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.XLarge)),
		}),

		SizeConstraint = React.createElement(View, {
			sizeConstraint = { MaxSize = Constants.BottomBarSizeConstraint },
			tag = "align-x-center auto-y col gap-large size-full-0",
		}, {
			TextBoxContainer = React.createElement(
				View,
				{ tag = "size-full-2100 bg-surface-100 padding-medium radius-medium" },
				{
					TextBox = React.createElement("TextBox", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						ClearTextOnFocus = false,
						ClipsDescendants = true,
						Font = Enum.Font.BuilderSans,
						MaxVisibleGraphemes = 140,
						MultiLine = false,
						PlaceholderColor3 = tokens.Color.Content.Muted.Color3,
						PlaceholderText = creationFlow.getLocalization(
							CreationFlowLocalization.PublishingDescription
						),
						ShowNativeInput = true,
						Text = text,
						TextColor3 = tokens.Color.ActionStandard.Foreground.Color3,
						TextSize = tokens.FontSize.FontSize_400,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						[React.Change.Text] = callback2,
						[React.Event.FocusLost] = callback,
					}),
				}
			),

			CTAs = React.createElement(
				View,
				{
					LayoutOrder = 2,
					tag = "align-x-center auto-y align-y-bottom anchor-bottom-center gap-small position-bottom-center row size-full-0",
				},
				{
					PostButton = React.createElement(Button, {
						fillBehavior = Foundation.Enums.FillBehavior.Fill,
						LayoutOrder = 1,
						onActivated = props.onPublish,
						size = InputSize.Medium,
						text = creationFlow.getLocalization(CreationFlowLocalization.PublishingCtaPrimary),
						variant = ButtonVariant.Emphasis,
						width = UDim.new(0.5, 0),
					}),

					ReturnToEditingButton = React.createElement(Button, {
						fillBehavior = Foundation.Enums.FillBehavior.Fill,
						LayoutOrder = 2,
						text = creationFlow.getLocalization(CreationFlowLocalization.PublishingCtaSecondary),
						variant = ButtonVariant.Standard,
						width = UDim.new(0.5, 0),
						onActivated = props.onReturnToEditing,
						size = InputSize.Medium,
					}),
				}
			),

			Disclaimer = React.createElement(Text, {
				LayoutOrder = 3,
				tag = "auto-xy text-body-small content-neutral text-align-x-center text-align-y-top",
				Text = creationFlow.getLocalization(CreationFlowLocalization.CreationTooltip),
			}),
		}),
	})
end

return DescriptionView