local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local ContextActionService = game:GetService("ContextActionService")

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default

local VIPServerConfigurationView = require(script.Parent.VIPServerConfigurationView)
local types = require(PurchasePrompt.types)

local function trim(text: string) -- 2 equivalent calls inferred from this helper
	return (text:match("^%s*(.-)%s*$"))
end

local function getOtherPlayers(players)
	local players2 = {}
	for _, player in players:GetPlayers() do
		if player ~= players.LocalPlayer then
			table.insert(players2, player)
		end
	end
	return players2
end

local function useVIPServerConfigurationViewModel(data)
	local locales = useLocalization({
		title = "Feature.PrivateServers.Heading.ConfigurePrivateServer",
		purchased = { "IAPExperience.PurchasePrompt.Body.PurchaseCompleted", ITEM_NAME = data.gameName },
		serverName = "Feature.PrivateServers.Label.ServerName",
		whoCanJoin = "Feature.PrivateServers.Label.WhoCanJoin",
		searchPeople = "Feature.PrivateServers.Label.SearchPeople",
		inThisServer = "Feature.PrivateServers.Label.InThisServer",
		noOne = "Feature.AccountSettings.Label.DropDown.NoOne",
		add = "CommonUI.Features.Label.Add",
		friendsAllowed = "Feature.PrivateServers.Label.FriendsAllowed",
		friendsAllowedDescription = "Feature.PrivateServers.Description.FriendsAllowed",
		privateServerLink = "Feature.PrivateServers.Label.PrivateServerLink",
		anyoneWithThisLinkCanJoin = "Feature.PrivateServers.Label.AnyoneWithThisLinkCanJoin",
		generate = "Feature.PrivateServers.Action.Generate",
		generateLinkPlaceholder = "Feature.PrivateServers.Label.PrivateServerGenerateLinkPlaceholder",
		somethingWentWrong = "CommonUI.Messages.Response.SomethingWentWrong",
		continue = "CommonUI.Controls.Action.Continue",
	})

	local serverName, setServerName = React.useBinding(data.defaultServerName)
	local searchText, setSearchText = React.useState("")

	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)

	local state3, setState3 = React.useState({})
	local state4, setState4 = React.useState({})
	local state5, setState5 = React.useState(nil)

	local linkText, setLinkText = React.useBinding("")
	local isGeneratingLink, setIsGeneratingLink = React.useState(false)
	local isLinkCopied, setIsLinkCopied = React.useState(false)
	local ref = React.useRef(nil)
	local isSaving, setIsSaving = React.useState(false)
	local hasError, setHasError = React.useState(false)
	local state6, setState6 = React.useState(function()
		return getOtherPlayers(data.players)
	end)

	local ref2 = React.useRef(false)
	local ref3 = React.useRef(false)
	local ref4 = React.useRef(true)

	React.useEffect(function()
		data.logEvent({
			event_type = "show",
			component = "private_server_config",
			subscription_status = "active",
			server_active = true,
			friends_allowed = false,
			price = data.price,
			offer_type = data.offerType,
			num_server_members = 0,
		})
	end, {})

	React.useEffect(function()
		ref4.current = true
		return function()
			ref4.current = false
			if ref.current then
				task.cancel(ref.current)
			end
		end
	end, {})

	React.useEffect(function()
		local playerAddedConnection = data.players.PlayerAdded:Connect(function(player)
			setState6(function(list)
				if table.find(list, player) then
					return list
				end
				local clone = table.clone(list)
				table.insert(clone, player)
				return clone
			end)
		end)

		local playerRemovingConnection = data.players.PlayerRemoving:Connect(function(player)
			setState6(function(items)
				local result = {}
				for _, item in items do
					if item ~= player then
						table.insert(result, item)
					end
				end
				return result
			end)
		end)
		return function()
			playerAddedConnection:Disconnect()
			playerRemovingConnection:Disconnect()
		end
	end, { data.players })
	local trimmed = trim(searchText) -- inferred equivalent call
	local flag = (utf8.len(trimmed) or 0) >= 3

	React.useEffect(function()
		if not flag then
			setState4({})
			return nil
		end

		local flag2 = true
		local thread = task.delay(0.3, function()
			data.searchUsers(trimmed)
				:andThen(function(p)
					if flag2 then
						setState4(p)
					end
				end)
				:catch(function()
					if flag2 then
						setState4({})
					end
				end)
		end)
		return function()
			flag2 = false
			task.cancel(thread)
		end
	end, { trimmed, flag, data.searchUsers })

	local callback = React.useCallback(function(key: number, p: string?)
		setState3(function(p2)
			local clone = table.clone(p2)
			if p then
				clone[key] = p
			else
				clone[key] = nil
			end
			return clone
		end)
	end, {})

	local players = React.useMemo(function()
		local result = {}
		for _, state in state6 do
			local userId, displayName = state.UserId, state.DisplayName
			local isAdded = state3[userId] ~= nil
			table.insert(result, {
				userId = userId,
				displayName = displayName,
				isAdded = isAdded,
				onToggleAdded = function()
					callback(userId, if isAdded then nil else displayName)
				end,
			})
		end
		return result
	end, { state6, state3, callback })

	local userId = data.players.LocalPlayer.UserId
	local searchResults = React.useMemo(function()
		local result = {}
		if not flag then
			return result
		end
		for _, state in state4 do
			if state.userId ~= userId and state3[state.userId] == nil then
				table.insert(result, {
					userId = state.userId,
					displayName = state.displayName,
					onSelected = function()
						callback(state.userId, state.displayName)
						setSearchText("")
					end,
				})
			end
		end
		return result
	end, { flag, state4, state3, userId, callback })

	local addedPlayers = React.useMemo(function()
		local result = {}
		for userId, displayName in state3 do
			table.insert(result, {
				userId = userId,
				displayName = displayName,
				onRemove = function()
					callback(userId, nil)
				end,
			})
		end
		table.sort(result, function(a, b)
			return a.displayName < b.displayName
		end)
		return result
	end, { state3, callback })

	local onGenerateLink = React.useCallback(function()
		if ref2.current then
			return
		end
		ref2.current = true
		setIsGeneratingLink(true)
		setHasError(false)
		data.logEvent({
			event_type = "click",
			component = "private_server_config",
			subcomponent = "generate_private_server_link_btn",
			action = "generate",
		})

		data.generateLink()
			:andThen(function(p: string)
				if ref4.current then
					setState5(p)
					setLinkText(p)
					setIsGeneratingLink(false)
				end
			end)
			:catch(function()
				ref2.current = false
				if ref4.current then
					setIsGeneratingLink(false)
					setHasError(true)
				end
			end)
	end, { data.generateLink, data.logEvent, setLinkText })

	local onLinkTextChanged = React.useCallback(function(p: string)
		if state5 ~= nil and p ~= state5 then
			setLinkText(state5)
		end
	end, { state5, setLinkText })

	local onCopyLink = React.useCallback(function()
		if state5 == nil then
			return
		end
		data.logEvent({
			event_type = "click",
			component = "private_server_config",
			subcomponent = "copy_private_server_link_btn",
		})
		default:setClipboardText({
			context = "PurchasePromptVIPServerLink",
			text = state5,
		})

		setIsLinkCopied(true)
		if ref.current then
			task.cancel(ref.current)
		end
		ref.current = task.delay(2, function()
			ref.current = nil
			setIsLinkCopied(false)
		end)
	end, { state5, data.logEvent })

	local onFriendsAllowedChanged = React.useCallback(function(flag: boolean)
		data.logEvent({
			event_type = "click",
			component = "private_server_config",
			subcomponent = "friends_allowed_toggle",
			target_state = flag and "enabled" or "disabled",
		})
		setState2(flag)
	end, { data.logEvent })

	local onSave = React.useCallback(
		function()
			if ref3.current then
				return
			end
			ref3.current = true
			setIsSaving(true)
			setHasError(false)

			local defaultServerName = trim(serverName:getValue()) -- inferred equivalent call
			local usersToAdd = {}
			for k in state3 do
				table.insert(usersToAdd, k)
			end
			data.logEvent({
				event_type = "click",
				component = "private_server_config",
				subcomponent = "cta_btn",
				added_count = #usersToAdd,
				friends_allowed = state2,
			})

			data.save({
				name = if defaultServerName ~= "" and defaultServerName ~= data.defaultServerName
					then defaultServerName
					else nil,
				friendsAllowed = state2,
				usersToAdd = usersToAdd,
			}):andThen(function()
				if ref4.current then
					data.onSaved()
				end
			end)
				:catch(function()
					ref3.current = false
					if ref4.current then
						setIsSaving(false)
						setHasError(true)
					end
				end)
		end,
		{
			serverName,
			state3,
			state2,
			data.save,
			data.onSaved,
			data.defaultServerName,
			data.logEvent,
		}
	)

	local isSearchMenuOpen = #searchResults > 0 and not state

	local onSearchTextChanged = React.useCallback(function(p: string)
		setState(false)
		setSearchText(p)
	end, {})

	local onSearchMenuDismissed = React.useCallback(function()
		setState(true)
	end, {})

	local onDismiss = React.useCallback(function()
		data.logEvent({ event_type = "click", component = "private_server_config", subcomponent = "cancel_btn" })
		data.onClose()
	end, { data.onClose, data.logEvent })

	local callback2 = React.useCallback(function()
		if isSearchMenuOpen then
			setState(true)
		elseif not ref3.current then
			onDismiss()
		end
	end, { isSearchMenuOpen, onDismiss })

	local focusRootRef = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		isAutoFocusRoot = true,
		isFocusable = not isSearchMenuOpen,
	})

	local ref5 = React.useRef(callback2)
	ref5.current = callback2

	React.useEffect(function()
		ContextActionService:BindCoreAction(
			"VIPServerConfigurationCancelButtonBind",
			function(_, userInputState)
				if userInputState == Enum.UserInputState.Begin then
					ref5.current()
				end
			end,
			false,
			Enum.KeyCode.ButtonB
		)
		return function()
			ContextActionService:UnbindCoreAction("VIPServerConfigurationCancelButtonBind")
		end
	end, {})

	return {
		locales = locales,
		serverName = serverName,
		onServerNameChanged = setServerName,
		searchText = searchText,
		onSearchTextChanged = onSearchTextChanged,
		isSearchMenuOpen = isSearchMenuOpen,
		onSearchMenuDismissed = onSearchMenuDismissed,
		searchResults = searchResults,
		players = players,
		addedPlayers = addedPlayers,
		friendsAllowed = state2,
		onFriendsAllowedChanged = onFriendsAllowedChanged,
		link = state5,
		linkText = linkText,
		onLinkTextChanged = onLinkTextChanged,
		isGeneratingLink = isGeneratingLink,
		onGenerateLink = onGenerateLink,
		onCopyLink = onCopyLink,
		isLinkCopied = isLinkCopied,
		hasError = hasError,
		isSaving = isSaving,
		onSave = onSave,
		onCancel = callback2,
		onDismiss = onDismiss,
		focusRootRef = focusRootRef,
	}
end

return useVIPServerConfigurationViewModel