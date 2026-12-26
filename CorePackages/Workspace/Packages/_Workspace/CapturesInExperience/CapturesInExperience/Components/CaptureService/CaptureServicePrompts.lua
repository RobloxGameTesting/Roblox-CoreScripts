local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local Constants = require(Package.Constants)
local PromptConnections = require(Package.Components.CaptureService.PromptConnections)
local PromptType = require(Package.Enums.PromptType)
local SaveCapturesPrompt = require(Package.Components.CaptureService.SaveCapturesPrompt)
local ShareCapturePrompt = require(Package.Components.CaptureService.ShareCapturePrompt)

local CapturePermissionsPromptV2 = require(Package.Components.CaptureService.CapturePermissionsPromptV2)

local Types = require(Package.Types)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local CapturePermissionsPromptVsByCapturePermissions = {
	[PromptType.SaveCaptures] = SaveCapturesPrompt,
	[PromptType.ShareCapture] = ShareCapturePrompt,
}

if game:GetEngineFeature("CaptureServiceGalleryPermissionPrompt") then
	CapturePermissionsPromptVsByCapturePermissions[PromptType.CapturePermissions] = CapturePermissionsPromptV2
end

local function CaptureServicePrompts(_)
	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Prompts[1]
	end)

	local promptData = result and result.PromptData
	local promptId = result and result.PromptId
	local promptType = result and result.PromptType

	local prompt
	if promptType then
		local capturePermissionsPromptVsByCapturePermission = CapturePermissionsPromptVsByCapturePermissions[promptType]
		if capturePermissionsPromptVsByCapturePermission then
			prompt = React.createElement(capturePermissionsPromptVsByCapturePermission, {
				promptData = promptData,
				promptId = promptId,
			})
		else
			error(`Unexpected prompt type: {promptType}!`)
		end
	end

	return React.createElement(React.Fragment, {}, {
		PromptConnections = React.createElement(PromptConnections),

		Prompt = prompt,
	})
end

return CaptureServicePrompts