local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local CaptureService = require(Package.Services.CaptureService)

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local ReactUtils = require(parent.ReactUtils)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEventConnection = ReactUtils.useEventConnection

local CapturesPolicy = require(Package.App.CapturesPolicy)
local PromptTriggered = require(Package.Actions.PromptTriggered)
local PromptType = require(Package.Enums.PromptType)
local Types = require(Package.Types)
local ToastTriggered = require(Package.Actions.ToastTriggered)
local CapturesToastType = require(Package.Enums.CapturesToastType)
local CaptureType = require(Package.Enums.CaptureType)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local FFlagCapturesEnableDownloadPromptForU13 = require(Package.Flags.FFlagCapturesEnableDownloadPromptForU13)

local function fn(p)
	local dispatch = useDispatch()

	local callback = React.useCallback(function(p: number, contents)
		local v = { contents = contents }

		dispatch(PromptTriggered(p, PromptType.SaveCaptures, v))
	end, {})

	useEventConnection(CaptureService.OpenSaveCapturesPrompt, callback)

	local callback2 = React.useCallback(function(p2: number, content, launchData: string)
		local v = {
			content = content,
			isU13LocalSavePrompt = FFlagCapturesEnableDownloadPromptForU13 and not p.enableShareCaptureCTA,
			launchData = launchData,
		}

		local captureSavedInternalConnection
		if FFlagCapturesEnableDownloadPromptForU13 or p.enableShareCaptureCTA then
			dispatch(PromptTriggered(p2, PromptType.ShareCapture, v))
		else
			captureSavedInternalConnection = CaptureService.CaptureSavedInternal:Connect(function(data)
				if content.Object ~= nil then
					if FFlagEnableCapturesGalleryRetrievalCoreScript then
						if data.CaptureTime ~= content.Object.CaptureTime then
							return
						end
					elseif
						data.type == CaptureType.Video
						and data.videoCapture.CaptureTime ~= content.Object.CaptureTime
					then
						return
					end
				end

				local captureInfo
				if FFlagEnableCapturesGalleryRetrievalCoreScript then
					captureInfo = data
				elseif data.type == CaptureType.Video then
					captureInfo = data.videoCapture
				else
					captureInfo = data.filePath
				end

				if captureSavedInternalConnection then
					captureSavedInternalConnection:Disconnect()
				end

				CaptureService:SaveCapturesToExternalStorageAsync({ captureInfo })
				dispatch(ToastTriggered(CapturesToastType.CaptureSavedToDevice, {
					captureInfo = captureInfo,
				}))
			end)
			CaptureService:GetCaptureFilePathAsync(content)
		end
	end, { p.enableShareCaptureCTA })

	useEventConnection(CaptureService.OpenShareCapturePrompt, callback2)

	local callback3 = React.useCallback(function(p, _)
		dispatch(PromptTriggered(p, PromptType.CapturePermissions, {}))
	end, {})

	if game:GetEngineFeature("CaptureServiceGalleryPermissionPrompt") then
		useEventConnection(CaptureService.OpenCapturePermissionsPrompt, callback3)
	end

	return React.createElement(React.Fragment, {}, {})
end

fn = CapturesPolicy.connect(function(p)
	return { enableShareCaptureCTA = p.enableShareCaptureCTA() }
end)(fn)

return fn