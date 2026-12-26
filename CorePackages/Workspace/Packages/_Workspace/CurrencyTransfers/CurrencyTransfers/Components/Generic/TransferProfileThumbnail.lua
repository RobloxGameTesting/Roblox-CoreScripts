local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)

local GetFFlagCurrencyTransferFlowUIImprovementFix = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFlowUIImprovementFix)

local FFlagCurrencyTransferUseProfileFrameThumbnail = require(CurrencyTransfers.Flags.FFlagCurrencyTransferUseProfileFrameThumbnail)

local Foundation = require(parent.Foundation)
local Image = Foundation.Image
local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions

local Size100x100 = Enum.ThumbnailSize.Size100x100

local function UserProfileThumbnail(state)
	local tokens = useTokens()
	if not state.thumbnailSize then
		state.thumbnailSize = Size100x100
	end

	local v
	if state.thumbnailSize == Enum.ThumbnailSize.Size48x48 then
		v = 48
	elseif state.thumbnailSize == Enum.ThumbnailSize.Size60x60 then
		v = 60
	else
		v = 150
	end

	local rbxthumb = getRbxthumbWithTypeSizeAndOptions(
		state.userId,
		Constants.RbxthumbTypes.AvatarHeadShot,
		v,
		true,
		nil,
		FFlagCurrencyTransferUseProfileFrameThumbnail
	)

	local size = state.size or UDim2.fromOffset(80, 80)
	local flag = false
	local createElement = React.createElement
	local props = {
		tag = "col gap-xlarge auto-xy align-x-center align-y-center",
		LayoutOrder = state.layoutOrder,
	}
	local avatarContainer = React.createElement(View, {
		tag = "aspect-1-1 position-center-center anchor-center-center",
		Size = size,
	}, {
		AvatarImage = React.createElement(Image, {
			Image = rbxthumb,
			backgroundStyle = tokens.Color.Shift.Shift_300,
			tag = "size-full aspect-1-1 radius-circle align-x-center align-y-center",
		}),
	})
	local nameContainer

	if
		state.showUsername
		and (if GetFFlagCurrencyTransferFlowUIImprovementFix() then state.username or state.displayName else state.username)
	then
		nameContainer = React.createElement(
			View,
			{ tag = "col auto-y align-x-center" },
			{
				Name = React.createElement(Text, {
					Text = if GetFFlagCurrencyTransferFlowUIImprovementFix()
						then state.displayName or state.username or ""
						else state.username or "",
					tag = "text-title-medium content-emphasis text-align-x-center",
				}),
			}
		)
		flag = true
	end

	if not flag then
		nameContainer = nil
	end

	local children = {
		AvatarContainer = avatarContainer,
		NameContainer = nameContainer,
		HandleContainer = if GetFFlagCurrencyTransferFlowUIImprovementFix()
			then (if state.displayName and state.username then React.createElement(
				View,
				{ tag = "col auto-y padding-bottom-medium", LayoutOrder = 3 },
				{
					Handle = React.createElement(Text, {
						Text = "@" .. state.username,
						tag = "text-label-medium content-emphasis",
					}),
				}
			) else nil)
			elseif state.displayName
			then React.createElement(
				View,
				{ tag = "col auto-y padding-bottom-medium", LayoutOrder = 3 },
				{
					Handle = React.createElement(Text, {
						Text = "@" .. state.displayName,
						tag = "text-label-medium content-emphasis",
					}),
				}
			)
			else nil,
	}
	return createElement(View, props, children)
end

return UserProfileThumbnail