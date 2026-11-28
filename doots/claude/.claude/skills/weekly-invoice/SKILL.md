---
name: weekly-invoice
description: Draft weekly Fractional CTO invoice for Sean / Brother Creative Agency in Wave (next.waveapps.com) via claude-in-chrome. Takes hour blocks + client + work, fills the invoice, stops before saving/sending so the human approves.
---

# Wave invoice for Brother Creative Agency

Source: ~/notes/brother-agency/hours.md (user opens it with the `hrs` alias).
Free-form notes, one work block per line or bullet, e.g.
"Nov 26 12pm-1pm, Northwest Seminary, website build pre-planning".
Blocks given in chat are added on top of the file's.

## Before touching the browser

0. Read hours.md. If it has no entries, ask the user for the week's blocks.
   Otherwise list what you found and ask: "Anything else this week not in
   hours.md?" Don't fill Wave until confirmed.
1. Parse each block. Compute hours from time range (12pm-1pm = 1; 1:30-3 = 1.5).
2. Group blocks with the same client AND same work into one line item, summing hours.
3. If any block lacks client, work description, or a clear time range, ask the
   user (AskUserQuestion) before starting. Never invent the work text.
4. Show the user the computed line items (client, work, hours) in one short
   table. Proceed unless they correct it.

## Browser steps (claude-in-chrome, load tools in one ToolSearch)

Business id: b5432c1e-3981-4681-b98e-ae198fbe6975 (IT'S US STUDIO).

1. New tab -> https://next.waveapps.com/b5432c1e-3981-4681-b98e-ae198fbe6975/invoices/add
   (NOT /invoices/new, that 404s). Page shows a spinner for ~3s; wait then screenshot.
2. Click "Add a customer" -> search box auto-focuses -> type "Brother Creative" ->
   click "Brother Creative Agency / Sean Witzke".
3. Payment due: click the calendar icon right of the Payment due field. Picker has
   presets on the right: click "Within 15 Days". Field shows "Within 15 days" below.
4. For each line item:
   - Click "Add an item" -> item search dropdown opens -> click "Fractional CTO"
     (default price $40.00; keep item default unless user says otherwise).
   - Click the description box on that row. Type `Client: <client>`, press
     shift+Enter, type `Work: <work>`.
   - Hours field defaults to 1. If different, triple_click hours field and type value.
5. Screenshot the line items + totals. Check subtotal = sum(hours) x 40.

## Stop

Do NOT click "Save and continue", approve, or send. Leave the tab open and tell
the user: invoice number, due date, line items, total. The human saves,
approves and sends.

## Mark invoiced in hours.md

After the user confirms the invoice is saved (ask if they haven't said), move
the entries that went on this invoice to the bottom of hours.md under a heading
`## Invoiced #<number> (<invoice date>)`. Don't delete anything; the user
deletes invoiced sections themselves. Leave un-invoiced entries at the top.
When reading hours.md (step 0), ignore everything under an `## Invoiced` heading.
Don't commit in ~/notes unless asked (other agents work in that repo).

## Known hangups

- Each computer action reported "use browser_batch"; batch click+type+screenshot
  where coordinates are already known.
- A stray Wave tab (settings/user-management) appeared in the MCP group once
  during the first run; ignore it, don't act in it.
- Wave MCP alternative: no official Wave MCP; third-party ones use Wave's GraphQL
  API with an OAuth token (invoiceCreate mutation). Could replace the UI flow.
