local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local isSelectionWithinVisible = require(script.Parent.isSelectionWithinVisible)
local chatFocusRequestSignal = require(ExpChat.ShortcutNav.chatFocusRequestSignal)
local FFlagExpChatGenericChatFocus = require(ExpChat.Flags.FFlagExpChatGenericChatFocus)

return function()
	local signal, fn = createSignal(false)
	local signal2, setTabBarVisible = createSignal(false)

	local signal3, fn2 = createSignal(nil)

	local signal4, fn3 = createSignal(nil)

	local signal5, fn4 = createSignal(nil)

	local ancestor
	local currentTabBarRoot
	local function getIsChatFocused()
		return isSelectionWithinVisible(GuiService.SelectedCoreObject, ancestor)
	end
	local function getIsTabBarFocused()
		return isSelectionWithinVisible(GuiService.SelectedCoreObject, currentTabBarRoot)
	end

	local function focusChatInputBar()
		fn(true)
		if FFlagExpChatGenericChatFocus then
			chatFocusRequestSignal:fire()
		end
	end
	local function unfocusChatInputBar()
		fn(false)
		if FFlagExpChatGenericChatFocus then
			local focusedTextBox = UserInputService:GetFocusedTextBox()
			if focusedTextBox ~= nil and ancestor ~= nil and focusedTextBox:IsDescendantOf(ancestor) then
				focusedTextBox:ReleaseFocus()
			end

			if GuiService.MenuIsOpen then
				GuiService:SetMenuIsOpen(false, "ExperienceChat")
			end
		end
	end

	return {
		getChatInputBarFocused = signal,
		getIsChatFocused = getIsChatFocused,
		getIsTabBarFocused = getIsTabBarFocused,
		getIsTabBarVisible = signal2,
		getTabNavFocusRequestTime = signal3,
		getTabNavFocusTabName = signal4,
		getChatInputBarFocusRequestTime = signal5,
		focusChatInputBar = focusChatInputBar,
		unfocusChatInputBar = unfocusChatInputBar,
		setChatRoot = function(chatRoot)
			ancestor = chatRoot
		end,
		setTabBarRoot = function(tabBarRoot)
			currentTabBarRoot = tabBarRoot
		end,
		setTabBarVisible = setTabBarVisible,
		requestTabNavFocus = function(p: string, p2: number?)
			fn3(p)
			fn2(p2 or os.clock())
		end,
		clearTabNavFocusRequest = function()
			fn3(nil)
			fn2(nil)
		end,
		requestChatInputBarFocus = function(p: number?)
			fn4(p or os.clock())
		end,
		clearChatInputBarFocusRequest = function()
			fn4(nil)
		end,
	}
end