vim.api.nvim_create_autocmd("LspAttach", {
    desc = "enable completion",
    callback = function(ev)
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
        local bufnr = ev.buf
        if not client.server_capabilities.completionProvider then return end

        local chars = {}; for i = 32, 126 do table.insert(chars, string.char(i)) end
        client.server_capabilities.completionProvider.triggerCharacters = chars

        vim.lsp.completion.enable(true, client.id, bufnr, {
            autotrigger = true,
        })
    end
})

vim.lsp.config("*", {})
if vim.fn.executable("pyright-langserver") == 1 then
    vim.lsp.enable("pyright")
end
if vim.fn.executable("rust-analyzer") == 1 then
    vim.lsp.enable("rust_analyzer")
end

