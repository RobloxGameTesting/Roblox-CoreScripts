local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local PeopleService = require(parent.PeopleService)
local SignalsReact = require(parent.SignalsReact)

local Constants = require(PeopleReactView.Constants)

local Button = Foundation.Button
local ButtonSize = Foundation.Enums.ButtonSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local useSignalState = SignalsReact.useSignalState

local function PlatformNameSection(props)
	local tokens = useTokens()

	local PeopleUtility = React.useMemo(function()
		return PeopleService.getService("PeopleUtility")
	end, {})

	local PeopleListStore = React.useMemo(function()
		return PeopleService.getService("PeopleListStore")
	end, {})

	local platformName = React.useMemo(function()
		return PeopleListStore.getPlatformName(props.UserId)
	end, { props.UserId })

	local platformProfileId = React.useMemo(function()
		return PeopleListStore.getPlatformProfileId(props.UserId)
	end, { props.UserId })

	local text = useSignalState(platformName)
	local signalState = useSignalState(platformProfileId)

	local selectable = React.useMemo(function()
		return PeopleUtility.canShowPlatformProfile(signalState)
	end, { signalState })

	local onActivated = React.useCallback(function()
		PeopleUtility.showPlatformProfile(signalState)
	end, { signalState })

	local ref = React.useRef(nil)

	local ref2 = React.useCallback(function(state)
		ref.current = state

		if state and selectable then
			state.NextSelectionLeft = state
			state.NextSelectionRight = nil
		end
	end, { selectable })

	local v = text and type(text) == "string" and string.len(text) > 0

	if not v then
		return nil
	end

	return React.createElement(
		View,
		{ tag = "row gap-xsmall align-y-center auto-x size-0-full", LayoutOrder = -1 },
		{
			PlatformIconContainer = React.createElement(
				View,
				{ tag = "auto-xy", LayoutOrder = 1 },
				{
					PlatformIcon = React.createElement("ImageLabel", {
						Image = Constants.PEOPLEPAGE.PERSON_ROW.PLATFORM_LOGO_IMAGE,
						Size = UDim2.fromOffset(tokens.Size.Size_900, tokens.Size.Size_900),
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						ImageColor3 = tokens.Color.Content.Default.Color3,
					}),
				}
			),
			PlatformNameButton = React.createElement(Button, {
				onActivated = onActivated,
				text = text,
				variant = ButtonVariant.Text,
				size = ButtonSize.Small,
				isDisabled = not selectable,
				Selectable = selectable,
				LayoutOrder = 2,
				ref = ref2,
			}),
		}
	)
end

return PlatformNameSection