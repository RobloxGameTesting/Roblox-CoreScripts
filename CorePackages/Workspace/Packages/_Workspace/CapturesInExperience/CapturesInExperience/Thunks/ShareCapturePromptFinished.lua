local Package = script.Parent.Parent

local CaptureService = require(Package.Services.CaptureService)

local ExternalShareSourceType = require(Package.Enums.ExternalShareSourceType)
local PromptDismissed = require(Package.Actions.PromptDismissed)
local ShareCapture = require(Package.Thunks.ShareCapture)
local ToastTriggered = require(Package.Actions.ToastTriggered)

local CapturesToastType = require(Package.Enums.CapturesToastType)
local CaptureType = require(Package.Enums.CaptureType)
local Types = require(Package.Types)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

return function(p, data, flag: boolean)
	return function(object)
		object:dispatch(PromptDismissed(p))

		if flag then
			if data.isU13LocalSavePrompt then
				task.spawn(function()
					local content = data.content
					local captureSavedInternalConnection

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
						object:dispatch(ToastTriggered(CapturesToastType.CaptureSavedToDevice, {
							captureInfo = captureInfo,
						}))
					end)

					CaptureService:GetCaptureFilePathAsync(data.content)
				end)
			else
				task.spawn(function()
					local captureFilePathAsync = CaptureService:GetCaptureFilePathAsync(data.content)

					local content = data.content
					local isVideoCapture = content.Object ~= nil and content.Object:IsA("VideoCapture")

					local object2
					if FFlagEnableCapturesGalleryRetrievalCoreScript and content.Object ~= nil then
						object2 = content.Object
					else
						object2 = {
							contentId = content.Uri or "rbxtemp://0",
							filePath = isVideoCapture and "" or captureFilePathAsync,
							type = if isVideoCapture then CaptureType.Video else CaptureType.Screenshot,
							videoCapture = if isVideoCapture then content.Object else nil,
						}
					end

					object:dispatch(ShareCapture(object2, ExternalShareSourceType.Prompt, data.launchData))
				end)
			end
		end

		CaptureService:OnSharePromptFinished(p, flag)
	end
end