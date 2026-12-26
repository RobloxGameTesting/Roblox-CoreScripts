local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Display = require(parent.Display)
local Enums = require(EditProfile.Common.Enums)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local GetDisplayStore = Display.GetDisplayStore
local useEditProfileScreenConfig = require(EditProfile.Hooks.useEditProfileScreenConfig)
local EditProfileModal = require(EditProfile.BaseComponents.EditProfileModal)
local EditProfileScreen = require(EditProfile.BaseComponents.EditProfileScreen)
local FocusNavigatorWrapper = require(EditProfile.Utils.FocusNavigatorWrapper)
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagSplitPaneFullBleedEditProfile = require(parent.SharedFlags).FFlagSplitPaneFullBleedEditProfile

local function EditorSlot(props)
	local ref = React.useRef(nil)

	React.useLayoutEffect(function()
		local host = props.host
		host.Parent = ref.current
		return function()
			host.Parent = nil
		end
	end, { props.host })

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		ref = ref,
	})
end

local function createEditorHost()
	local editorHost = Instance.new("Frame")
	editorHost.Name = "EditorHost"
	editorHost.BackgroundTransparency = 1
	editorHost.BorderSizePixel = 0
	editorHost.Size = UDim2.fromScale(1, 0)
	editorHost.AutomaticSize = Enum.AutomaticSize.Y
	return editorHost
end

local function EditProfileScreenViewAdapter(p)
	local params = p.navigation.state.params
	local editProfileScreenConfig = useEditProfileScreenConfig(params.screen)
	local displayStore = GetDisplayStore(false)
	local tokens = useTokens()

	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)

	React.useEffect(function()
		if ref.current and ref.current.focus and not ref2.current then
			ref2.current = true
			ref.current.focus()
		end
	end, { ref.current })

	local element = React.useMemo(function()
		local props = {
			registerSaveHandler = editProfileScreenConfig.registerSaveHandler,
			textBoxRef = ref,
		}
		if editProfileScreenConfig.updateErrorState then
			props.updateErrorState = editProfileScreenConfig.updateErrorState
		end
		return (React.createElement(editProfileScreenConfig.component, props))
	end, { editProfileScreenConfig.component, editProfileScreenConfig.registerSaveHandler, ref })

	local fullBleed = FFlagAXEnableProfileTab and p.navigation.state.params.fullBleed == true

	local element2 = element
	local portal
	if FFlagSplitPaneFullBleedEditProfile then
		local paneHost = React.useContext(require(parent.SplitPane).PaneHostContext)
		if paneHost ~= nil then fullBleed = not paneHost.isFullScreen end

		local host = React.useMemo(createEditorHost, {})
		React.useEffect(function()
			return function()
				host:Destroy()
			end
		end, { host })
		element2 = React.createElement(EditorSlot, { host = host })
		portal = ReactRoblox.createPortal(element, host)
	end

	local joined = Cryo.Dictionary.join(editProfileScreenConfig, {
		component = if FFlagSplitPaneFullBleedEditProfile then element2 else element,
		isDisabled = editProfileScreenConfig.hasError == true,

		fullBleed = fullBleed,
	})

	local isSmall = displayStore.getDisplaySize(false) == Enum.DisplaySize.Small

	local content
	if isSmall or fullBleed then
		content = React.createElement(EditProfileScreen, joined)
	else
		content = React.createElement(EditProfileModal, joined)
	end

	if fullBleed then
		return FocusNavigatorWrapper({ onClose = editProfileScreenConfig.onClose }, {
			Content = content,
			Editor = if FFlagSplitPaneFullBleedEditProfile then portal else nil,
		})
	end

	return FocusNavigatorWrapper({ onClose = editProfileScreenConfig.onClose }, {
		React.createElement("ImageButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = tokens.Color.Common.Scrim.Transparency,
			BackgroundColor3 = tokens.Color.Common.Scrim.Color3,
			Active = true,
			AutoButtonColor = false,
			[React.Event.Activated] = if not isSmall then editProfileScreenConfig.onClose else nil,
		}, { Content = content }),
		Editor = if FFlagSplitPaneFullBleedEditProfile then portal else nil,
	})
end

return EditProfileScreenViewAdapter