local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local IconSize = Foundation.Enums.IconSize
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local ReducerDependencies = require(parent.NotificationsCommon).ReducerDependencies
local ShareLinksNetworking = ReducerDependencies.ShareLinksNetworking
local ShareLinksRodux = ReducerDependencies.ShareLinksRodux

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local DeviceInfo = require(parent.NotificationsCommon).DeviceInfo
local Throttle = require(parent.NotificationsCommon).Throttle
local Popover = Foundation.Popover

local PopoverAlign = Foundation.Enums.PopoverAlign

local function FriendsMenuShareGameInviteLink(p)
	local dispatch = useDispatch()
	local desktopDevice = DeviceInfo.isDesktopDevice()
	local isOpen, setIsOpen = React.useState(false)
	local function fn()
		if desktopDevice and isOpen then
			return
		end

		dispatch(ShareLinksNetworking.GenerateLink.API({
			linkType = ShareLinksRodux.Enums.LinkType.ExperienceInvite.rawValue(),
		}))
			:andThen(function(p)
				if p and p.responseBody and p.responseBody.shortUrl and default then
					default:shareUrl({
						url = p.responseBody.shortUrl,
						context = "V1Menu",
					})
				end
			end)
			:catch(function(message)
				warn(message)
			end)
	end
	local localization = useLocalization({
		copyLink = not desktopDevice and "Feature.SocialShare.ShareWithPeopleYouKnow"
			or "Feature.SocialShare.Label.CopyLinkToShareWithPeople",
		copied = "Feature.SocialShare.Label.Copied",
	})

	return React.createElement(Foundation.View, {
		tag = "row size-full-1400 padding-x-xxlarge gap-medium align-y-center",
		LayoutOrder = p.layoutOrder,
		onActivated = Throttle(function()
			fn()
			if desktopDevice then
				setIsOpen(true)
				task.delay(2, function()
					setIsOpen(false)
				end)
			end
		end),
	}, {
		PopoverRoot = React.createElement(Popover.Root, { isOpen = isOpen }, {
			ShareIconContainer = React.createElement(Foundation.View, {
				tag = "col radius-circle bg-surface-300 align-x-center align-y-center",
				Size = UDim2.fromOffset(56, 56),
			}, {
				ShareIcon = React.createElement(Foundation.Icon, {
					name = not desktopDevice and "icons/actions/share" or "icons/menu/link",
					size = IconSize.Medium,
				}),
			}),
			PopoverAnchor = React.createElement(Popover.Anchor, nil, {
				LabelText = React.createElement(Foundation.Text, {
					tag = "text-title-large size-full align-x-left text-align-x-left",
					Text = localization.copyLink,
				}),
			}),
			Content = React.createElement(Popover.Content, {
				tags = "size-full auto-y",
				hasArrow = false,
				align = PopoverAlign.End,
			}, {
				CopiedPopoverText = React.createElement(Foundation.Text, {
					tag = "auto-xy text-title-small text-align-x-center padding-medium",
					Text = localization.copied,
				}),
			}),
		}),
	})
end

return FriendsMenuShareGameInviteLink