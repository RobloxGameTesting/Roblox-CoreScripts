local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local EditBio = require(script.Parent.EditBio)
local Promise = require(parent.Promise)

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local EditProfileStore = require(EditProfile.Stores.EditProfileStore)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local AnalyticsServiceV2 = require(EditProfile.Analytics.AnalyticsServiceV2)

local function EditBioContainer(p)
	local localUserId = useLocalUserId()
	local description = EditProfileStore.getDescription(localUserId)
	local signalState = useSignalState(description.data) or ""

	local bioText, setBioText = React.useState(signalState)
	local errorCode, setErrorCode = React.useState(nil)

	local onDataChange = React.useCallback(function(p)
		setBioText(p)
		setErrorCode(nil)
	end, {})

	React.useEffect(function()
		setBioText(signalState)
	end, { signalState })

	React.useEffect(function()
		p.registerSaveHandler(function()
			return EditProfileStore.updateDescription(localUserId, bioText):catch(function(err)
				if err then
					local code
					if err.errors and err.errors[1] then
						code = err.errors[1].code
					elseif err.statusCode then
						code = err.statusCode
					end

					if code then
						setErrorCode(code)
						AnalyticsServiceV2.sendError(code)
					end
					return Promise.reject(err)
				end
			end)
		end)
	end, { p.registerSaveHandler, localUserId, bioText })

	return React.createElement(EditBio, {
		bioText = bioText,
		onDataChange = onDataChange,
		errorCode = errorCode,
		textBoxRef = p.textBoxRef,
	})
end

return EditBioContainer