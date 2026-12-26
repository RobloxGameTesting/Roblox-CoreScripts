local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local dependencies = require(FriendsLanding.dependencies)

local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local withStyle = UIBlox.Style.withStyle
local withLocalization = dependencies.withLocalization
local ContextualMenu = UIBlox.App.Menu.ContextualMenu
local MenuDirection = UIBlox.App.Menu.MenuDirection
local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)
local Images = UIBlox.App.ImageSet.Images
local mapStateToProps = require(FriendsLanding.Components.FriendsLandingContainer.mapStateToProps)
local RoactRodux = dependencies.RoactRodux
local SocialLibraries = dependencies.SocialLibraries
local compose = SocialLibraries.RoduxTools.compose
local FriendsNetworking = dependencies.FriendsNetworking
local EnumScreens = require(FriendsLanding.EnumScreens)
local memoize = dependencies.memoize
local Otter = dependencies.Otter
local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()

local FriendsLandingContextualMenu = Roact.PureComponent:extend("FriendsLandingContextualMenu")

local motorOverrideOptions = {
	motorCallback = Otter.instant,
	open = { targetValue = 1 },
	close = { targetValue = 0 },
}

function FriendsLandingContextualMenu:init()
	function self.onClose()
		if self.props.navigation then
			self.props.navigation.goBack()
		end
	end

	self.onUnfriend = memoize(function(toastTitle, iconImage)
		self.props.navigation.navigate(EnumScreens.GenericToast, {
			toastProps = {
				toastContent = {
					toastTitle = toastTitle,
					iconImage = iconImage,
				},
			},
		})
	end)

	self.onActivated = memoize(function(a, b)
		return function()
			local userId = self.props.navigation.state.params.userId
			if userId ~= nil then
				local unfriend = friendsStore.Unfriend(userId)

				unfriend:andThen(function()
					self.onUnfriend(a, Images["icons/actions/friends/friendRemove"])
				end)
					:catch(function()
						self.onUnfriend(b)
					end)
			end
			self.onClose()
		end
	end)
end

function FriendsLandingContextualMenu:render()
	return withStyle(function(_)
		return withLocalization({
			unfriend = "Feature.Friends.Action.Unfriend",
			error = "Feature.Toast.NetworkingError.SomethingIsWrong",
			success = "Feature.Friends.Action.FriendRemoved",
		})(function(props)
			local unfriend = props.unfriend
			local success = props.success
			local err = props.error

			return Roact.createElement(ContextualMenu, {
				buttonProps = {
					{
						icon = Images["icons/actions/friends/friendRemove"],
						text = unfriend,
						onActivated = self.onActivated(success, err),
					},
				},
				open = true,
				menuDirection = MenuDirection.Up,
				openPositionY = UDim.new(1, -24),
				screenSize = self.props.screenSize,
				onDismiss = self.onClose,
				closeBackgroundVisible = false,
				motorOverrideOptions = motorOverrideOptions,
			})
		end)
	end)
end

return compose(
	RoactRodux.connect(mapStateToProps, function(callback)
		return {
			unfriendTargetUserId = function(p)
				return callback(FriendsNetworking.UnfriendTargetUserId.API(p))
			end,
		}
	end),
	FriendsLandingContext.connect(function(p, _)
		return { screenSize = p.screenSize }
	end)
)(FriendsLandingContextualMenu)