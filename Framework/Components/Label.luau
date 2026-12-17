local TextService = game:GetService("TextService")
local Label = {}

-- Measure at the rendered width. Fractional UI scales can move a word onto
-- another line, even when the section's width in UI units hasn't changed.
local function paragraph(window, section, row)
	local UI = window.UI
	-- Leave the divider in place and add breathing room above the first line.
	row.topPadding = 4
	local body = UI:text(row.root, "Body", row.text, 0, 0, UI:span(), 20, nil, false, nil, nil, "Controls", false, true)
	body.TextWrapped, body.TextTruncate = true, Enum.TextTruncate.None
	body.TextYAlignment = Enum.TextYAlignment.Top
	local last
	function row:fit(width)
		local scale, face = window.scale.Scale, UI.faces.Controls
		if width <= 0 or scale <= 0 then return end
		if last and last.width == width and last.scale == scale and last.face == face and last.text == self.text then return end
		local request = {width = width, scale = scale, face = face, text = self.text}
		last = request
		local params = Instance.new("GetTextBoundsParams")
		params.Text, params.Font = self.text, body.FontFace
		params.Width, params.Size = math.max(1, math.floor(width * scale)), body.TextSize * scale
		local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
		params:Destroy()
		-- A font load can yield while a newer resize or text update finishes.
		if last ~= request or not body.Parent then return end
		if not ok then
			last = nil
			warn("[Leny] Paragraph [" .. self.id .. "] could not measure text: " .. tostring(bounds))
			return
		end
		self.height = math.max(20, math.ceil((bounds.Y + 2) / scale))
		self.root.Size = UDim2.new(1, -2*(section.padding or 12), 0, self.height)
		body.Size = UDim2.fromScale(1, 1)
	end
	return body
end

function Label.create(window,section,options,wrap)
	local spec = table.clone(options)
	spec.save = false
	local row = section:row(spec,20,wrap and "Paragraph" or "Label")
	local UI = window.UI
	local title
	if wrap then
		title = paragraph(window, section, row)
	else
		title = UI:caption(row.root,"Text",spec.text,0,0,UI:span(),20,"PrimaryTextColor")
	end
	function row:set(text)
		self.text,title.Text = text,text
		if section.reflow then
			if wrap then section.reflow() end
			return
		end
		row.owner.layoutHeight = nil
		window:layout()
	end
	return row
end

return Label
