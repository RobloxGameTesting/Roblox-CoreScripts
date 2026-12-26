local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)
local Logger = require(MomentsCreation.Logger)

local function completeMomentUpload(p: number, data)
	data.uploadStore.setSuccess(p)
	MomentsCommon.Analytics.reportMomentsCreationStep("upload", "success")
	local feedStore = data.feedStore
	if feedStore then
		feedStore.prependItem({ assetId = p })
	end
	local myCreationsStore = data.myCreationsStore
	if myCreationsStore then
		myCreationsStore.prependItem({ assetId = p })
		myCreationsStore.invalidateCount()
	end
	data.onPostedToFeed()
	Logger:debug(
		"event=completion assetId={} MomentsUseBackendPostStatusNotification={} localSuccessToast={}",
		tostring(p),
		tostring(true),
		"suppressed"
	)
end

return completeMomentUpload