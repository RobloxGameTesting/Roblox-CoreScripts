local CaptureService = game:GetService("CaptureService")

local Package = script.Parent.Parent
local parent = Package.Parent

local ToastTriggered = require(Package.Actions.ToastTriggered)
local CapturesToastType = require(Package.Enums.CapturesToastType)
local FFlagCapturesInExpUseMomentsCreation = require(Package.Flags.FFlagCapturesInExpUseMomentsCreation)
local FFlagCapturesInExpMomentFailedToast = require(Package.Flags.FFlagCapturesInExpMomentFailedToast)

if FFlagCapturesInExpUseMomentsCreation then
	local MomentsCreation = require(parent.MomentsCreation)
	local _MomentsTypes = require(parent.MomentsTypes)
	local publishMomentWithTags = MomentsCreation.publishMomentWithTags

	return function(p, p2, p3, p4: string?, p5: number?, flag: boolean?)
		return function(object)
			local fn = if FFlagCapturesInExpMomentFailedToast
				then function()
					object:dispatch(ToastTriggered(CapturesToastType.MomentFailed))
				end
				else nil

			local result = publishMomentWithTags(
				p,
				p2,
				p3,
				p4,
				p5,
				flag,
				fn
			)
			if result then
				object:dispatch(ToastTriggered(CapturesToastType.MomentProcessing))
			end
		end
	end
end

local MomentsCreationFlow = require(parent.MomentsCreationFlow)
local MomentsCreation = require(parent.MomentsCreation)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local normalizeMomentMetadata = require(Package.Utils.normalizeMomentMetadata)

local GetFFlagMomentsUseUploadPostAsync = MomentsCommon.Flags.GetFFlagMomentsUseUploadPostAsync
local makePostMetadata = MomentsCreation.makePostMetadata

return function(p, p2, p3, p4)
	return function(object)
		local momentMetadata = normalizeMomentMetadata(p2)

		if GetFFlagMomentsUseUploadPostAsync() then
			local postMetadata = makePostMetadata(p2, p)
			pcall(function()
				(p4 or game:GetService("MomentsService")):CreatePostAsync(postMetadata)
			end)
		else
			pcall(function()
				CaptureService:UploadCaptureAndPostMoment(p, momentMetadata, p3)
			end)
		end
		object:dispatch(ToastTriggered(CapturesToastType.MomentProcessing))
	end
end