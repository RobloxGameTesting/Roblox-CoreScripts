local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local HeaderBar = UIBlox.App.Bar.HeaderBar
local IconButton = UIBlox.App.Button.IconButton
local Images = UIBlox.App.ImageSet.Images

local AppHeaderBar = require(parent.AppHeaderBar)

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local UserSearchHeaderInput = require(script.Parent.UserSearchHeaderInput)

local FFlagUserSearchGoBackOnCancel = require(parent.SharedFlags).FFlagUserSearchGoBackOnCancel

local function UserSearchHeaderBar(props)
	local searchKeyword = props.searchKeyword
	local onSubmitSearch = props.onSubmitSearch
	local onBackClick = props.onBackClick
	local focusOnSearchInput = props.focusOnSearchInput
	local headerHeight = props.headerHeight

	local localization = useLocalization({
		titleText = "Feature.AddFriends.Label.InputPlaceholder.SearchForPeopleAltCapitalization",
		placeholderText = "Feature.AddFriends.Label.InputPlaceholder.SearchForPeopleAltCapitalization",
		cancelText = "Feature.Chat.Action.Cancel",
	})

	local shouldHideSecondaryLeftItem, setShouldHideSecondaryLeftItem = React.useState(true)
	local captureFocusOnMount, setCaptureFocusOnMount = React.useState(focusOnSearchInput)
	local initialInputText, setInitialInputText = React.useState(searchKeyword)

	local onActivated = React.useCallback(function()
		setShouldHideSecondaryLeftItem(true)
		setCaptureFocusOnMount(true)
	end, {})

	local onCancel = React.useCallback(function()
		if FFlagUserSearchGoBackOnCancel then
			setInitialInputText("")
			onBackClick()
		else
			setShouldHideSecondaryLeftItem(false)
			setInitialInputText("")
		end
	end, { if FFlagUserSearchGoBackOnCancel then onBackClick else nil })

	local renderLeft = React.useMemo(function()
		if shouldHideSecondaryLeftItem then
			return function() end
		end
		return AppHeaderBar.makeBackButton(function()
			onBackClick()
		end)
	end, { shouldHideSecondaryLeftItem, onBackClick })

	local renderCenter = React.useCallback(
		function()
			if not shouldHideSecondaryLeftItem then
				return nil
			end
			return React.createElement(UserSearchHeaderInput, {
				initialInputText = initialInputText,
				searchPlaceholderText = localization.placeholderText,
				cancelText = localization.cancelText,
				captureFocusOnMount = captureFocusOnMount,
				onSubmit = onSubmitSearch,
				onCancel = onCancel,
			})
		end,
		{
			shouldHideSecondaryLeftItem,
			searchKeyword,
			captureFocusOnMount,
			onSubmitSearch,
			onCancel,
			localization.placeholderText,
			localization.cancelText,
		}
	)

	local renderRight = React.useCallback(function()
		if shouldHideSecondaryLeftItem then
			return nil
		end
		return React.createElement(IconButton, {
			size = UDim2.fromOffset(0, 0),
			icon = Images["icons/common/search"],
			onActivated = onActivated,
		})
	end, { shouldHideSecondaryLeftItem, onActivated })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, headerHeight),
	}, {
		headerBar = React.createElement(HeaderBar, {
			title = localization.titleText,
			renderLeft = renderLeft,
			renderCenter = renderCenter,
			renderRight = renderRight,
			shouldHideSecondaryLeftItem = shouldHideSecondaryLeftItem,
			barHeight = headerHeight,
			isSecondary = true,
			paddingTop = UDim.new(0, 0),
			paddingBottom = UDim.new(0, 0),
		}),
	})
end

return UserSearchHeaderBar