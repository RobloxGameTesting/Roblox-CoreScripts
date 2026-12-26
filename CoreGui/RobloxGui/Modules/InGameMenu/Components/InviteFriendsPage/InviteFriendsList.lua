local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t

local RoactGamepad = require(CorePackages.Packages.RoactGamepad)

local Package = script.Parent.Parent.Parent

local PlayerLabelV2 = require(Package.Components.PlayerLabelV2)
local GetFFlagIGMGamepadSelectionHistory = require(Package.Flags.GetFFlagIGMGamepadSelectionHistory)

local Divider = require(Package.Components.Divider)
local SendInviteButton = require(script.Parent.SendInviteButton)
local SearchBox = require(script.Parent.SearchBox)
local BarOnTopScrollingFrame = require(Package.Components.BarOnTopScrollingFrame)
local PlayerSearchPredicate = require(Package.Utility.PlayerSearchPredicate)
local FocusHandler = require(Package.Components.Connection.FocusHandler)
local RootedConnection = require(Package.Components.Connection.RootedConnection)

local Constants = require(Package.Resources.Constants)
local InviteStatus = Constants.InviteStatus

local InviteUserToPlaceId = require(Package.Thunks.InviteUserToPlaceId)

local placeId = tostring(game.PlaceId)

local InviteFriendsList = Roact.PureComponent:extend("InviteFriendsList")

InviteFriendsList.validateProps = t.strictInterface({
	friends = t.array(t.strictInterface({
		IsOnline = t.boolean,
		Id = t.integer,
		Username = t.string,
		DisplayName = t.string,
	})),
	invitesState = t.table,
	shouldForgetPreviousSelection = GetFFlagIGMGamepadSelectionHistory() and t.optional(t.boolean) or nil,
	dispatchInviteUserToPlaceId = t.callback,
	canCaptureFocus = t.boolean,
	searchBoxRef = t.table,
})

function InviteFriendsList:init()
	self.playerRefs = RoactGamepad.createRefCache()

	self.state = { searchText = "" }
	self.inviteAnimationInProgress = {}
end

function InviteFriendsList:renderListEntries()
	local friends = self.props.friends

	local len = #friends
	local layoutOrder = 1

	local count = 0
	local children = {
		ListLayout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		}),
	}
	for i, friend in pairs(friends) do
		local id = tostring(friend.Id)
		local userInviteStatus = self.props.invitesState[id]
		local visible = PlayerSearchPredicate(self.state.searchText, friend.Username, friend.DisplayName)

		if visible then
			count += 1
		end

		children["friend_" .. i] = Roact.createElement(PlayerLabelV2, {
			username = friend.Username,
			displayName = friend.DisplayName,
			userId = friend.Id,
			isOnline = friend.IsOnline,
			isSelected = false,
			LayoutOrder = layoutOrder,
			Visible = visible,
			[Roact.Ref] = self.playerRefs[i],

			onActivated = function()
				local isPending = userInviteStatus == InviteStatus.Pending
				local isSuccess = userInviteStatus == InviteStatus.Success
				local entry = self.inviteAnimationInProgress[friend.Id]
				if not isPending and not isSuccess and not entry then
					self.props.dispatchInviteUserToPlaceId(id, placeId)
				end
			end,
		}, {
			InviteButton = Roact.createElement(SendInviteButton, {
				userInviteStatus = userInviteStatus,
				onActivated = function()
					self.props.dispatchInviteUserToPlaceId(id, placeId)
				end,
				animationBegun = function()
					self.inviteAnimationInProgress[friend.Id] = true
				end,
				animationEnded = function()
					self.inviteAnimationInProgress[friend.Id] = nil
				end,
			}),
		})

		layoutOrder += 1

		if i < len then
			children["divider_" .. layoutOrder] = Roact.createElement(Divider, {
				LayoutOrder = layoutOrder,
				Size = UDim2.new(1, -104, 0, 1),
				Visible = visible,
			})

			layoutOrder += 1
		end
	end

	return children, count
end

function InviteFriendsList:render()
	local children, count = self:renderListEntries()

	local friendsList = Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
	}, {
		SearchBox = Roact.createElement(SearchBox, {
			Size = UDim2.new(1, -48, 0, 36),
			Position = UDim2.new(0.5, 0, 0, 8),
			AnchorPoint = Vector2.new(0.5, 0),
			searchUpdated = function(searchText)
				self:setState({ searchText = searchText })
			end,
			searchCleared = function()
				self:setState({ searchText = "" })
				if self.props.canCaptureFocus then
					GuiService.SelectedCoreObject = self.props.searchBoxRef:getValue()
				end
			end,
			itemRef = self.props.searchBoxRef,
		}),

		List = Roact.createElement(BarOnTopScrollingFrame, {
			Position = UDim2.new(0, 0, 0, 64),
			Size = UDim2.new(1, 0, 1, -64),
			CanvasSize = UDim2.new(1, 0, 0, count * 72),
		}, children),
	})

	local shouldForgetPreviousSelection
	if GetFFlagIGMGamepadSelectionHistory() then
		shouldForgetPreviousSelection = self.props.shouldForgetPreviousSelection
	end

	return Roact.createElement(RootedConnection, {
		render = function(p)
			return Roact.createElement(FocusHandler, {
				isFocused = self.props.canCaptureFocus and p,
				shouldForgetPreviousSelection = shouldForgetPreviousSelection,
				didFocus = GetFFlagIGMGamepadSelectionHistory() and function(selectedCoreObject)
					GuiService.SelectedCoreObject = selectedCoreObject
						or self:getFirstVisiblePlayerRef()
						or self.props.searchBoxRef:getValue()
				end or function()
					GuiService.SelectedCoreObject = self:getFirstVisiblePlayerRef()
						or self.props.searchBoxRef:getValue()
				end,
			}, { FriendsList = friendsList })
		end,
	})
end

function InviteFriendsList:getFirstVisiblePlayerRef()
	local friends = self.props.friends
	for k, friend in pairs(friends) do
		local playerSearchPredicate = PlayerSearchPredicate(self.state.searchText, friend.Username, friend.DisplayName)
		if playerSearchPredicate then
			return self.playerRefs[k]:getValue()
		end
	end
	return nil
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local isMainPagePageKey
	if GetFFlagIGMGamepadSelectionHistory() then
		isMainPagePageKey = data.menuPage == Constants.MainPagePageKey or data.currentZone == 0
	end

	return {
		invitesState = data.invites,
		shouldForgetPreviousSelection = isMainPagePageKey,
	}
end, function(callback)
	return {
		dispatchInviteUserToPlaceId = function(id, placeId)
			callback(InviteUserToPlaceId(id, placeId))
		end,
	}
end)(InviteFriendsList)