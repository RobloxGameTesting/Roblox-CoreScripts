local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local getFilePickerService = require(BuildExperience.FilePicker.getFilePickerService)
local FFlagBuildChatFilePickerErrorMessages = require(BuildExperience.Flags.FFlagBuildChatFilePickerErrorMessages)
local FFlagBuildChatCapturesMaxImagesMessage = require(BuildExperience.Flags.FFlagBuildChatCapturesMaxImagesMessage)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)

local function usePickFiles(data)
	local pickerOptions = data.pickerOptions
	local result = React.useMemo(getFilePickerService, {})
	local result2 = React.useMemo(function()
		return result ~= nil and result:IsSupported(pickerOptions)
	end, { result, pickerOptions })

	local ref = React.useRef(data.onAddPickedFiles)
	ref.current = data.onAddPickedFiles

	local ref2 = React.useRef(false)
	React.useEffect(function()
		return function()
			ref2.current = true
		end
	end, {})

	local remainingCount = data.remainingCount
	local flag = remainingCount > 0

	local v
	local fn
	local dismissMaxMessage
	if not FFlagBuildChatCapturesMaxImagesMessage then
		local state, setState = React.useState(nil)
		v = state
		fn = setState
		React.useEffect(function()
			if flag then
				setState(nil)
			end
		end, { flag })
		dismissMaxMessage = React.useCallback(function()
			setState(nil)
		end, {})
	end

	local pickError
	local fn2
	local dismissPickError
	if FFlagBuildChatFilePickerErrorMessages then
		local state, setState = React.useState(nil)
		pickError = state
		fn2 = setState
		dismissPickError = React.useCallback(function()
			setState(nil)
		end, {})
	end

	local pick = if result ~= nil and result2 and data.onAddPickedFiles ~= nil
		then function()
			if not flag then
				if FFlagBuildChatAttachmentTelemetry and data.onPickFinished ~= nil then
					data.onPickFinished({ status = "AtLimit", addedCount = 0, truncated = false })
				end
				if FFlagBuildChatCapturesMaxImagesMessage then
					data.onPickAtLimit()
				else
					fn(function(value: number?)
						return (value or 0) + 1
					end)
				end
				return
			end
			local clone = table.clone(pickerOptions)
			clone.MaxCount = remainingCount

			task.spawn(function()
				local filesAsync = result:PickFilesAsync(clone)
				local current = ref.current
				if FFlagBuildChatAttachmentTelemetry and data.onPickFinished ~= nil then
					local refCurrent = ref2.current or current == nil
					data.onPickFinished({
						status = filesAsync.Status,
						addedCount = if refCurrent then 0 else #filesAsync.Files,
						truncated = filesAsync.Truncated,
					})
				end
				if ref2.current or current == nil then
					for _, file in filesAsync.Files do
						file:Destroy()
					end
					return
				end
				if FFlagBuildChatFilePickerErrorMessages then
					local reason = filesAsync.Status ~= "Success" and filesAsync.Status ~= "Cancelled" and "Failed"
						or filesAsync.Truncated and "Truncated"
						or nil

					if reason ~= nil then
						fn2(function(p)
							return {
								reason = reason,
								count = (if p then p.count else 0) + 1,
								addedCount = if reason == "Truncated" then #filesAsync.Files else nil,
							}
						end)
					end
				end
				if #filesAsync.Files > 0 then
					current(filesAsync.Files)
				end
			end)
		end
		else nil

	return {
		pick = pick,
		maxMessageCount = if FFlagBuildChatCapturesMaxImagesMessage then nil elseif flag then nil else v,

		dismissMaxMessage = dismissMaxMessage,
		pickError = pickError,
		dismissPickError = dismissPickError,
	}
end

return usePickFiles