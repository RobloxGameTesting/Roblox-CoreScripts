local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t
local RoactRodux = InGameMenuDependencies.RoactRodux
local Cryo = InGameMenuDependencies.Cryo

local Package = script.Parent.Parent

local Constants = require(Package.Resources.Constants)
local Promise = require(Package.Utility.Promise)
local withLocalization = require(Package.Localization.withLocalization)

local Page = require(Package.Components.Page)
local ThemedTextLabel = require(Package.Components.ThemedTextLabel)
local PageNavigationWatcher = require(Package.Components.PageNavigationWatcher)
local FocusHandler = require(Package.Components.Connection.FocusHandler)
local RootedConnection = require(Package.Components.Connection.RootedConnection)

local InviteFriendsList = require(script.InviteFriendsList)
local AddFriendsNow = require(script.AddFriendsNow)
local LoadingFriendsError = require(script.LoadingFriendsError)

local GetFFlagIGMGamepadSelectionHistory = require(Package.Flags.GetFFlagIGMGamepadSelectionHistory)

local InviteFriendsPage = Roact.PureComponent:extend("InviteFriendsPage")

InviteFriendsPage.validateProps = t.strictInterface({
	pageTitle = t.string,
	canCaptureFocus = t.optional(t.boolean),
	PlayersService = t.union(t.Instance, t.table),
	menuPage = GetFFlagIGMGamepadSelectionHistory() and t.string or nil,
})

InviteFriendsPage.defaultProps = { PlayersService = Players }

function InviteFriendsPage:init()
	self.backButtonRef = Roact.createRef()
	self.searchBoxRef = Roact.createRef()

	self.state = {
		loadingFriends = true,
		loadingFriendsError = false,
		friends = {},
	}
end

function InviteFriendsPage:renderLoadingPage()
	return withLocalization({ loading = "CoreScripts.InGameMenu.InviteFriends.Loading" })(function(p)
		return Roact.createElement(ThemedTextLabel, {
			Size = UDim2.new(1, 0, 1, 0),
			Text = p.loading,
			fontKey = "Header1",
			themeKey = "TextEmphasis",
		})
	end)
end

function InviteFriendsPage:renderError()
	return Roact.createElement(LoadingFriendsError, {
		onRetry = function()
			self:setState({
				loadingFriends = true,
				loadingFriendsError = false,
			})
			self:loadFriends()
		end,
		canCaptureFocus = self.props.canCaptureFocus,
	})
end

function InviteFriendsPage:renderNoFriends()
	return Roact.createElement(AddFriendsNow, { canCaptureFocus = self.props.canCaptureFocus })
end

local function sortFriends(a, b)
	if a.IsOnline == b.IsOnline then
		return a.Username:lower() < b.Username:lower()
	end
	return a.IsOnline and not b.IsOnline
end

function InviteFriendsPage:renderFriends()
	return Roact.createElement(InviteFriendsList, {
		friends = self.state.friends,
		canCaptureFocus = self.props.canCaptureFocus,
		searchBoxRef = self.searchBoxRef,
	})
end

function InviteFriendsPage:render()
	local state = self.state
	local children = {
		Watcher = Roact.createElement(PageNavigationWatcher, {
			desiredPage = "InviteFriends",
			onNavigateTo = function()
				self:loadFriends()
			end,
		}),
	}

	if state.loadingFriends then
		children.Loading = self:renderLoadingPage()
	elseif state.loadingFriendsError then
		children.ErrorLoading = self:renderError()
	elseif #state.friends == 0 then
		children.NoFriends = self:renderNoFriends()
	else
		children.FriendsList = self:renderFriends()
	end

	return Roact.createElement(RootedConnection, {
		render = function(p)
			return Roact.createElement(FocusHandler, {
				shouldForgetPreviousSelection = GetFFlagIGMGamepadSelectionHistory()
					and self.props.menuPage ~= "InviteFriends"
					or nil,

				isFocused = self.props.canCaptureFocus and state.loadingFriends and p,

				didFocus = function()
					GuiService.SelectedCoreObject = self.backButtonRef:getValue()
				end,
			}, {
				Page = Roact.createElement(Page, {
					pageTitle = self.props.pageTitle,
					buttonRef = self.backButtonRef,
					NextSelectionDown = self.searchBoxRef,
				}, children),
			})
		end,
	})
end

function InviteFriendsPage:didMount()
	self.mounted = true
	self:loadFriends()
end

function InviteFriendsPage:loadFriends()
	Promise.new(function(resolve, reject)
		coroutine.wrap(function()
			local localPlayer = self.props.PlayersService.LocalPlayer
			local success, result = pcall(function()
				return self.props.PlayersService:GetFriendsAsync(localPlayer.UserId)
			end)

			if not success then
				reject("Error loading friends")
				return
			end

			local v = {}

			while true do
				for _, item in ipairs(result:GetCurrentPage()) do
					v[#v + 1] = {
						IsOnline = item.IsOnline,
						Id = item.Id,
						Username = item.Username,
						DisplayName = item.DisplayName,
						itemRef = nil,
					}
				end

				if result.IsFinished then
					break
				end
				local success2 = pcall(function()
					result:AdvanceToNextPageAsync()
				end)
				if not success2 then
					reject("Error loading friends")
					return
				end
			end

			v = Cryo.List.sort(v, sortFriends)
			resolve(v)
		end)()
	end)
		:andThen(function(friends)
			if self.mounted then
				self:setState({
					loadingFriends = false,
					friends = friends,
				})
			end
		end)
		:catch(function()
			if self.mounted then
				self:setState({ loadingFriends = false, loadingFriendsError = true })
			end
		end)
end

function InviteFriendsPage:willUnmount()
	self.mounted = false
end

return RoactRodux.connect(function(data, _)
	local canCaptureFocus = data.menuPage == "InviteFriends"
		and data.isMenuOpen
		and data.displayOptions.inputType == Constants.InputType.Gamepad
		and not data.respawn.dialogOpen
		and data.currentZone == 1

	return {
		canCaptureFocus = canCaptureFocus,
		menuPage = GetFFlagIGMGamepadSelectionHistory() and data.menuPage or nil,
	}
end)(InviteFriendsPage)