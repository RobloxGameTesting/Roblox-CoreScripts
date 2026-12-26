local refreshOwnMomentsAfterPublish = require(script.Parent.refreshOwnMomentsAfterPublish)

local function setPublishedMomentOnUploadStore(success: number, p, value)
	local success2 = refreshOwnMomentsAfterPublish(success, value)
	if success2 ~= nil then
		p.setSuccess(success2)
	else
		p.setSuccess(success)
	end
end

return setPublishedMomentOnUploadStore