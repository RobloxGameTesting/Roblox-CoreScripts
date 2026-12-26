local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local HttpService = game:GetService("HttpService")

local Foundation = require(parent.Foundation)

local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailType = Foundation.Enums.ThumbnailType

local function getMediaContentUri(assetId: number, captureType, urlEncode: string?): string -- 1 equivalent call inferred from this helper
	local text = `rbxassetid://{assetId}`
	if captureType ~= Enum.CaptureType.Video or urlEncode == nil then
		return text
	end

	local FFlagAppChatMomentShareCardPermissionContextFix = require(AppChat.Flags.FFlagAppChatMomentShareCardPermissionContextFix)
	if FFlagAppChatMomentShareCardPermissionContextFix and game.GameId == 0 then
		return `{text}&accessContext={urlEncode}`
	end
	return `{text}&accessContext={urlEncode}&permissionContext=ignoreUniverse`
end

local function buildMomentShareCardMedia(data)
	local assetId = data.assetId
	local captureType = data.captureType
	if assetId == nil or captureType == nil then
		return nil
	end

	local assetAccessContext = data.assetAccessContext
	local urlEncode
	if assetAccessContext ~= nil and assetAccessContext ~= "" then
		urlEncode = HttpService:UrlEncode(assetAccessContext)
	end

	local content
	if assetId > 0 then
		content = Content.fromUri(
			if urlEncode ~= nil then `{getRbxThumb(ThumbnailType.Asset, assetId)}&accessContext={urlEncode}` else getRbxThumb(ThumbnailType.Asset, assetId)
		)
	end

	return {
		content = Content.fromUri(getMediaContentUri(assetId, captureType, urlEncode)), -- inferred equivalent call
		posterContent = content,
		captureType = captureType,
	}
end

return buildMomentShareCardMedia