local Foundation = script:FindFirstAncestor("Foundation")

local DialogSize = require(Foundation.Enums.DialogSize)

local Tokens = require(Foundation.Providers.Style.Tokens)

local DIALOG_SIZES = require(script.Parent.useDialogVariants).DIALOG_SIZES

local function getResponsiveSize(p: number, key, p2)
	local larges = {
		[DialogSize.Small] = p2.Padding.Large,
		[DialogSize.Medium] = p2.Padding.XLarge,
		[DialogSize.Large] = p2.Padding.XLarge,
	}

	local v = larges[key] * 2
	local scale = p2.Config.UI.Scale

	if p <= DIALOG_SIZES[DialogSize.Medium] * scale + v and key ~= DialogSize.Small then
		return DialogSize.Small
	end
	if p <= DIALOG_SIZES[DialogSize.Large] * scale + v and key == DialogSize.Large then
		return DialogSize.Medium
	end
	return key
end

return getResponsiveSize