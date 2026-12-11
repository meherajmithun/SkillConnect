const $ = (id) => document.getElementById(id);
let resource = "professionals";
let currentUser = null;

const resources = [
  "users",
  "professionals",
  "categories",
  "areas",
  "bookings",
  "quotes",
  "reviews",
  "promotions",
  "packages",
  "reports",
  "commissions",
];
const nameOnlyResources = new Set(["categories", "areas", "packages"]);
const mobileSummaryFields = {
  users: ["id", "username", "email", "role"],
  professionals: ["id", "business_name", "verified", "available"],
  categories: ["id", "name", "active", "icon"],
  areas: ["id", "name", "city"],
  bookings: ["id", "customer", "professional", "status"],
  quotes: ["id", "customer", "professional", "status"],
  reviews: ["id", "professional", "rating", "visible"],
  promotions: ["id", "professional", "status", "expires_at"],
  packages: ["id", "name", "days", "price"],
  reports: ["id", "reason", "resolved"],
  commissions: ["id", "business_name", "balance", "commission_due_date"],
};

function hasRole(...roles) {
  const role = currentUser?.admin_role || "super_admin";
  return role === "super_admin" || roles.includes(role);
}
function feedback(error, kind = "error") {
  const element = $("feedback");
  element.textContent = error?.message || error || "";
  element.dataset.kind = element.textContent ? kind : "";
}
function displayDate(value, dateOnly = false) {
  if (!value) return "—";
  const date = dateOnly ? new Date(`${value}T00:00:00`) : new Date(value);
  if (!Number.isFinite(date.getTime())) return String(value);
  return new Intl.DateTimeFormat(undefined, {
    dateStyle: "medium",
    ...(dateOnly ? {} : { timeStyle: "short" }),
  }).format(date);
}
function localDateValue(date = new Date()) {
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, "0")}-${String(date.getDate()).padStart(2, "0")}`;
}
function matchesFilter(row, filter) {
  if (!filter) return true;
  const [field, expected] = filter.split(":", 2);
  if (field === "balance")
    return expected === "outstanding"
      ? Number(row.balance) > 0
      : Number(row.balance) <= 0;
  if (field === "due_date")
    return expected === "custom"
      ? Boolean(row.commission_due_date)
      : !row.commission_due_date;
  return String(row[field]) === expected;
}
function applyFilters() {
  const query = $("search").value.trim().toLowerCase();
  const filter = $("filter").value;
  let visible = 0;
  for (const row of document.querySelectorAll(".record-row")) {
    const show =
      (!query || row.dataset.search.includes(query)) &&
      matchesFilter(
        row.dataset.record ? JSON.parse(row.dataset.record) : {},
        filter,
      );
    row.hidden = !show;
    const details = row.nextElementSibling;
    if (details?.classList.contains("commission-details-row") && !show)
      details.hidden = true;
    if (show) visible++;
  }
  const hasRecords = document.querySelectorAll(".record-row").length > 0;
  const empty = $("empty-state");
  empty.hidden = visible > 0;
  if (hasRecords && visible === 0)
    empty.textContent = "No records match your search or selected filter.";
}
async function api(path, method = "GET", body, retry = true) {
  const token = sessionStorage.getItem("access");
  const response = await fetch(`/api/${path}`, {
    method,
    headers: {
      "Content-Type": "application/json",
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  if (
    response.status === 401 &&
    retry &&
    sessionStorage.getItem("refresh") &&
    path !== "auth/login/"
  ) {
    const renewal = await fetch("/api/auth/refresh/", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ refresh: sessionStorage.getItem("refresh") }),
    });
    if (renewal.ok) {
      const pair = await renewal.json();
      sessionStorage.setItem("access", pair.access);
      sessionStorage.setItem("refresh", pair.refresh);
      return api(path, method, body, false);
    }
  }
  const data = await response.json();
  if (!response.ok) throw new Error(data.detail || "Request failed.");
  return data;
}
function button(label, task) {
  const element = document.createElement("button");
  element.type = "button";
  element.textContent = label;
  element.addEventListener("click", async () => {
    element.disabled = true;
    feedback();
    try {
      await task();
    } catch (error) {
      feedback(error);
    } finally {
      element.disabled = false;
    }
  });
  return element;
}
function editFields(resourceName, row) {
  const fields =
    resourceName === "categories"
      ? ["name", "icon", ...(row ? ["active"] : [])]
      : resourceName === "areas"
        ? ["name", "city", "map_location"]
        : ["name", "days", "price", ...(row ? ["active"] : [])];
  return fields.map((key) => ({
    name: key,
    label:
      key === "map_location" ? "Area centre on map" : key.replaceAll("_", " "),
    type:
      key === "map_location"
        ? "map"
        : ["days", "price"].includes(key)
          ? "number"
          : "text",
    step: key === "days" ? "1" : "any",
    ...(key === "days" || key === "price" ? { min: "1" } : {}),
    ...(key === "active"
      ? {
          options: [
            ["true", "Active"],
            ["false", "Inactive"],
          ],
        }
      : {}),
    value:
      key === "active" && row
        ? [true, 1, "true", "1"].includes(row[key])
          ? "true"
          : "false"
        : key === "map_location"
          ? { latitude: row?.latitude, longitude: row?.longitude }
          : row?.[key],
  }));
}
function itemName(resourceName) {
  return (
    { categories: "category", areas: "area", packages: "package" }[
      resourceName
    ] || "item"
  );
}
function fieldValues(fields, values) {
  return Object.fromEntries(
    fields.flatMap(({ name, type }) =>
      type === "map"
        ? [
            ["latitude", Number(values.latitude)],
            ["longitude", Number(values.longitude)],
          ]
        : [
            [
              name,
              name === "active"
                ? values[name] === "true"
                : type === "number"
                  ? Number(values[name])
                  : values[name].trim(),
            ],
          ],
    ),
  );
}
function recordValue(key, value) {
  if (key === "commission_due_date")
    return value ? displayDate(value, true) : "Standard deadline";
  if (value == null || value === "") return "—";
  if (
    [
      "active",
      "is_active",
      "verified",
      "visible",
      "resolved",
      "available",
    ].includes(key)
  )
    return [true, 1, "true", "1"].includes(value) ? "Yes" : "No";
  if (Array.isArray(value))
    return value.length
      ? value
          .map((item) =>
            typeof item === "object" && item !== null
              ? item.name ||
                item.title ||
                item.business_name ||
                (item.id == null ? JSON.stringify(item) : `#${item.id}`)
              : String(item),
          )
          .join(", ")
      : "—";
  return typeof value === "object" ? JSON.stringify(value) : String(value);
}
function actionDialog({ title, description = "", fields = [], submitLabel }) {
  const dialog = $("action-dialog");
  const form = $("action-form");
  const container = $("action-fields");
  form.reset();
  container.replaceChildren();
  $("action-dialog-title").textContent = title;
  $("action-dialog-description").textContent = description;
  $("action-dialog-description").hidden = !description;
  $("submit-action").textContent = submitLabel;
  for (const field of fields) {
    const label = document.createElement("label");
    label.textContent = field.label;
    if (field.type === "map") {
      label.className = "map-field";
      const latitude = document.createElement("input");
      latitude.type = "hidden";
      latitude.name = "latitude";
      const longitude = document.createElement("input");
      longitude.type = "hidden";
      longitude.name = "longitude";
      const status = document.createElement("span");
      status.className = "map-status";
      const map = window.createAreaMapPicker({
        latitude: field.value?.latitude,
        longitude: field.value?.longitude,
        onSelect: (point) => {
          latitude.value = String(point.latitude);
          longitude.value = String(point.longitude);
          status.textContent = "Area centre selected on the map.";
        },
      });
      status.textContent =
        map.dataset.selected === "true"
          ? "Area centre selected on the map."
          : "Tap or drag the map to choose the area centre.";
      if (map.dataset.selected === "true") {
        latitude.value = String(field.value.latitude);
        longitude.value = String(field.value.longitude);
      }
      label.append(map, status, latitude, longitude);
      container.append(label);
      continue;
    }
    let control;
    if (field.options) {
      control = document.createElement("select");
      for (const [value, text] of field.options)
        control.add(new Option(text, value));
    } else {
      control = document.createElement("input");
      control.type = field.type || "text";
      if (field.step) control.step = field.step;
      if (field.min != null) control.min = field.min;
      if (field.max != null) control.max = field.max;
    }
    control.name = field.name;
    control.required = field.required !== false;
    control.value = field.value == null ? "" : String(field.value);
    label.append(control);
    container.append(label);
  }
  return new Promise((resolve) => {
    let values = null;
    const submit = (event) => {
      event.preventDefault();
      const mapStatus = container.querySelector(".map-status");
      if (mapStatus && !form.elements.latitude.value) {
        mapStatus.textContent =
          "Choose the area centre on the map before saving.";
        return;
      }
      values = Object.fromEntries(new FormData(form));
      dialog.close();
    };
    const cancel = () => dialog.close();
    form.addEventListener("submit", submit);
    $("cancel-action").addEventListener("click", cancel);
    dialog.addEventListener(
      "close",
      () => {
        form.removeEventListener("submit", submit);
        $("cancel-action").removeEventListener("click", cancel);
        resolve(values);
      },
      { once: true },
    );
    dialog.showModal();
    container.querySelector("input, select")?.focus();
  });
}
async function metrics() {
  const data = await api("analytics/");
  $("metrics").replaceChildren();
  for (const [key, value] of Object.entries(data)) {
    const item = document.createElement("div");
    item.className = "metric";
    const label = document.createElement("span");
    label.className = "metric-label";
    label.textContent = key.replaceAll("_", " ");
    const amount = document.createElement("strong");
    amount.className = "metric-value";
    amount.textContent = String(value);
    item.append(label, amount);
    $("metrics").append(item);
  }
}
async function load() {
  feedback();
  const data = await api(`admin/${resource}/`);
  $("heading").textContent = resource[0].toUpperCase() + resource.slice(1);
  $("resource-summary").textContent =
    `${data.count} ${data.count === 1 ? "record" : "records"}`;
  const note = $("resource-note");
  note.hidden = resource !== "commissions";
  note.textContent =
    "Set a due date for an individual business. Unset dates use the standard daily deadline.";
  const tools = $("resource-tools");
  tools.hidden = data.results.length === 0;
  const nameOnlySearch = nameOnlyResources.has(resource);
  $("search").placeholder = nameOnlySearch
    ? "Search by name"
    : "Search by name, email, or ID";
  $("search").value = "";
  const filter = $("filter");
  filter.replaceChildren(new Option("All records", ""));
  if (resource === "commissions") {
    for (const [label, value] of [
      ["Outstanding balance", "balance:outstanding"],
      ["Balance settled", "balance:settled"],
      ["Custom due date", "due_date:custom"],
      ["Standard deadline", "due_date:standard"],
    ])
      filter.add(new Option(label, value));
  } else {
    const filterField = [
      "status",
      "resolved",
      "visible",
      "is_active",
      "verified",
    ].find((field) => data.results.some((row) => field in row));
    if (filterField) {
      const distinct = [
        ...new Set(data.results.map((row) => row[filterField])),
      ];
      for (const value of distinct) {
        const label =
          typeof value === "boolean" || filterField !== "status"
            ? `${filterField.replaceAll("_", " ")}: ${value ? "yes" : "no"}`
            : value[0].toUpperCase() + value.slice(1);
        filter.add(new Option(label, `${filterField}:${value}`));
      }
    }
  }
  $("empty-state").hidden = data.results.length > 0;
  $("empty-state").textContent =
    resource === "reports"
      ? "No reports have been submitted yet. Reports from customers will appear here."
      : `No ${resource} records are available yet.`;
  $("records").closest(".table-wrap").hidden = data.results.length === 0;
  document
    .querySelectorAll("#tabs button")
    .forEach((b) =>
      b.setAttribute("aria-current", String(b.textContent === resource)),
    );
  const canSuper = hasRole("super_admin");
  const canAdmin = hasRole("admin");
  const canFinance = hasRole("finance");
  const canContent = hasRole("content");

  $("add").hidden =
    !canSuper || !["categories", "areas", "packages"].includes(resource);
  $("create-staff").hidden = !canSuper || resource !== "users";
  document.querySelector("#commission-settings")?.remove();
  const settingsButton =
    resource === "commissions" && canFinance
      ? button("Commission settings", async () => {
          const settings = await api("admin/commission/settings/");
          const values = await actionDialog({
            title: "Commission settings",
            description:
              "Set the rate and daily deadline for business payments.",
            submitLabel: "Save settings",
            fields: [
              {
                name: "rate_percent",
                label: "Commission percentage",
                type: "number",
                min: "0",
                max: "100",
                step: "0.01",
                value: settings.rate_percent,
              },
              {
                name: "daily_deadline",
                label: "Daily deadline",
                type: "time",
                value: settings.daily_deadline,
              },
              {
                name: "timezone",
                label: "Time zone",
                value: settings.timezone,
              },
            ],
          });
          if (!values) return;
          await api("admin/commission/settings/", "PATCH", {
            rate_percent: Number(values.rate_percent),
            daily_deadline: values.daily_deadline,
            timezone: values.timezone.trim(),
          });
          await refresh();
        })
      : null;
  if (settingsButton) {
    settingsButton.id = "commission-settings";
    $("add").after(settingsButton);
  }
  const keys = data.results.length
    ? Object.keys(data.results[0]).filter(
        (k) =>
          ![
            "password",
            "user_id",
            "created_at",
            "updated_at",
            "entries",
            "payments",
            "latitude",
            "longitude",
            ...(resource === "commissions" ? ["due_at"] : []),
          ].includes(k),
      )
    : ["id"];
  $("columns").replaceChildren();
  const heading = document.createElement("tr");
  for (const key of [...keys, "Actions"]) {
    const th = document.createElement("th");
    th.textContent =
      key === "commission_due_date"
        ? "Commission due date"
        : key.replaceAll("_", " ");
    heading.append(th);
  }
  $("columns").append(heading);
  $("records").replaceChildren();
  for (const row of data.results) {
    const tr = document.createElement("tr");
    tr.className = "record-row";
    const titleKey = ["business_name", "name", "username"].find(
      (key) => row[key],
    );
    tr.dataset.title = String(
      (titleKey && row[titleKey]) || `${resource.slice(0, -1)} #${row.id}`,
    );
    const configuredSummary = mobileSummaryFields[resource] || [];
    const matchingSummary = keys.filter(
      (key) => configuredSummary.includes(key) && key !== titleKey,
    );
    const summary =
      matchingSummary.length >= 2
        ? matchingSummary
        : keys.filter((key) => key !== titleKey).slice(0, 4);
    const hiddenFields = keys.filter((key) => !summary.includes(key));
    tr.dataset.search = nameOnlySearch
      ? String(row.name ?? "").toLowerCase()
      : JSON.stringify(row).toLowerCase();
    tr.dataset.record = JSON.stringify(row);
    for (const key of keys) {
      const td = document.createElement("td");
      td.dataset.label =
        key === "commission_due_date"
          ? "Commission due date"
          : key.replaceAll("_", " ");
      td.textContent = recordValue(key, row[key]);
      if (hiddenFields.includes(key)) td.classList.add("record-secondary");
      tr.append(td);
    }
    const actions = document.createElement("td");
    actions.className = "actions-cell";
    actions.dataset.label = "Actions";
    if (hiddenFields.length) {
      const details = document.createElement("button");
      details.type = "button";
      details.className = "record-details secondary-button";
      details.textContent = "Show details";
      details.setAttribute("aria-expanded", "false");
      details.addEventListener("click", () => {
        const expanded = tr.classList.toggle("expanded");
        details.textContent = expanded ? "Hide details" : "Show details";
        details.setAttribute("aria-expanded", String(expanded));
      });
      actions.append(details);
    }
    const toggle = (field, label) =>
      actions.append(
        button(label, async () => {
          await api(`admin/${resource}/${row.id}/`, "PATCH", {
            [field]: !Boolean(row[field]),
          });
          await refresh();
        }),
      );
    if (resource === "users" && canAdmin)
      toggle("is_active", row.is_active ? "Deactivate" : "Activate");
    if (resource === "professionals" && canAdmin)
      toggle("verified", row.verified ? "Unverify" : "Verify");
    if (resource === "reviews" && canContent)
      toggle("visible", row.visible ? "Hide" : "Restore");
    if (resource === "reports" && canContent)
      actions.append(
        button(row.resolved ? "Reopen" : "Resolve", async () => {
          const values = await actionDialog({
            title: row.resolved ? "Reopen report" : "Resolve report",
            description: `Report #${row.id}`,
            submitLabel: row.resolved ? "Reopen report" : "Save resolution",
            fields: [
              {
                name: "resolution",
                label: "Resolution notes",
                value: row.resolution || "",
                required: false,
              },
            ],
          });
          if (!values) return;
          await api(`admin/reports/${row.id}/`, "PATCH", {
            resolved: !Boolean(row.resolved),
            resolution: values.resolution.trim(),
          });
          await refresh();
        }),
      );
    if (resource === "promotions" && canFinance) {
      if (row.status === "pending")
        actions.append(
          button("Confirm received payment", async () => {
            const confirmed = await actionDialog({
              title: "Confirm promotion payment",
              description:
                "Approve this promotion only after its payment has been received and independently verified.",
              submitLabel: "Confirm payment",
            });
            if (!confirmed) return;
            await api(`admin/promotions/${row.id}/confirm/`, "POST", {
              confirm: true,
            });
            await refresh();
          }),
        );
      if (row.status !== "cancelled")
        actions.append(
          button("Cancel", async () => {
            const confirmed = await actionDialog({
              title: "Cancel promotion",
              description:
                "This promotion will stop appearing in sponsored results.",
              submitLabel: "Cancel promotion",
            });
            if (!confirmed) return;
            await api(`admin/promotions/${row.id}/cancel/`, "POST", {});
            await refresh();
          }),
        );
    }
    if (resource === "commissions" && canFinance && Number(row.balance) > 0) {
      actions.append(
        button("Record and approve payment", async () => {
          const values = await actionDialog({
            title: "Record and approve payment",
            description: `Confirm the external payment for ${row.business_name} before saving it.`,
            submitLabel: "Approve payment",
            fields: [
              {
                name: "amount",
                label: "Amount received (BDT)",
                type: "number",
                min: "0.01",
                step: "0.01",
                value: row.balance,
              },
              { name: "reference", label: "Payment reference or receipt" },
              {
                name: "confirm",
                label: "Payment verified",
                options: [
                  ["", "Choose confirmation"],
                  ["true", "I have verified this payment"],
                ],
              },
            ],
          });
          if (!values) return;
          await api(
            `admin/commissions/${row.professional_id}/payments/`,
            "POST",
            {
              amount: Number(values.amount),
              reference: values.reference.trim(),
              confirm: true,
            },
          );
          await refresh();
        }),
      );
    }
    if (resource === "commissions" && canFinance) {
      const dueDate = document.createElement("input");
      dueDate.type = "date";
      dueDate.value = row.commission_due_date || "";
      dueDate.setAttribute(
        "aria-label",
        `Commission due date for ${row.business_name}`,
      );
      dueDate.className = "due-date-input";
      actions.append(dueDate);
      const warning = document.createElement("small");
      warning.className = "date-warning";
      const updateWarning = () => {
        const today = localDateValue();
        warning.textContent =
          dueDate.value && dueDate.value < today
            ? "The selected due date has passed."
            : "";
        warning.hidden = !warning.textContent;
      };
      dueDate.addEventListener("input", updateWarning);
      updateWarning();
      actions.append(warning);
      actions.append(
        button("Save due date", async () => {
          if (!dueDate.value) {
            feedback(new Error("Choose a due date first."));
            return;
          }
          await api(
            `admin/commissions/${row.professional_id}/due-date/`,
            "PATCH",
            { due_date: dueDate.value },
          );
          await refresh();
          feedback(`Due date saved for ${row.business_name}.`, "success");
        }),
      );
      if (row.commission_due_date)
        actions.append(
          button("Use standard deadline", async () => {
            await api(
              `admin/commissions/${row.professional_id}/due-date/`,
              "PATCH",
              { due_date: null },
            );
            await refresh();
            feedback(
              `Standard deadline restored for ${row.business_name}.`,
              "success",
            );
          }),
        );
    }
    let detailsRow = null;
    if (resource === "commissions") {
      const historyButton = button("View history", async () => {
        detailsRow.hidden = !detailsRow.hidden;
        historyButton.textContent = detailsRow.hidden
          ? "View history"
          : "Hide history";
      });
      actions.append(historyButton);
      detailsRow = document.createElement("tr");
      detailsRow.className = "commission-details-row";
      detailsRow.hidden = true;
      const detailsCell = document.createElement("td");
      detailsCell.colSpan = keys.length + 1;
      const groups = document.createElement("div");
      groups.className = "history-groups";
      const appendGroup = (title, records, describe, emptyText) => {
        const group = document.createElement("section");
        group.className = "history-group";
        const heading = document.createElement("h3");
        heading.textContent = title;
        group.append(heading);
        if (!records.length) {
          const empty = document.createElement("p");
          empty.textContent = emptyText;
          group.append(empty);
        } else {
          const list = document.createElement("ul");
          for (const record of records) {
            const item = document.createElement("li");
            item.textContent = describe(record);
            list.append(item);
          }
          group.append(list);
        }
        groups.append(group);
      };
      appendGroup(
        "Commission entries",
        row.entries || [],
        (entry) =>
          `Booking #${entry.booking_id} · BDT ${entry.commission_amount} · Due ${displayDate(entry.due_at)}`,
        "No commission entries recorded.",
      );
      appendGroup(
        "Payments recorded",
        row.payments || [],
        (payment) =>
          `BDT ${payment.amount} · ${payment.reference} · Approved ${displayDate(payment.approved_at)}`,
        "No payments recorded.",
      );
      detailsCell.append(groups);
      detailsRow.append(detailsCell);
    }
    if (["categories", "areas", "packages"].includes(resource) && canSuper)
      actions.append(
        button("Edit", async () => {
          const fields = editFields(resource, row);
          const values = await actionDialog({
            title: `Edit ${itemName(resource)}`,
            description: `Update record #${row.id}.`,
            submitLabel: "Save changes",
            fields,
          });
          if (!values) return;
          await api(
            `admin/${resource}/${row.id}/`,
            "PATCH",
            fieldValues(fields, values),
          );
          await refresh();
        }),
      );
    tr.append(actions);
    $("records").append(tr);
    if (detailsRow) $("records").append(detailsRow);
  }
  applyFilters();
}
async function refresh() {
  await metrics();
  await load();
}
async function enter() {
  const user = await api("me/");
  if (!user.is_staff) throw new Error("This account is not an administrator.");
  currentUser = user;
  const role = user.admin_role || "super_admin";
  const badge = $("user-badge");
  if (badge) {
    badge.textContent = `${user.username} (${role.replaceAll("_", " ")})`;
    badge.hidden = false;
  }
  $("login").hidden = true;
  $("dashboard").hidden = false;
  $("logout").hidden = false;
  await refresh();
}
$("login").addEventListener("submit", async (event) => {
  event.preventDefault();
  feedback();
  const values = Object.fromEntries(new FormData(event.target));
  try {
    const pair = await api("auth/login/", "POST", values);
    sessionStorage.setItem("access", pair.access);
    sessionStorage.setItem("refresh", pair.refresh);
    await enter();
  } catch (error) {
    sessionStorage.clear();
    feedback(error);
  }
});
$("logout").addEventListener("click", async () => {
  try {
    await api("auth/logout/", "POST", {
      refresh: sessionStorage.getItem("refresh"),
    });
  } catch {}
  currentUser = null;
  sessionStorage.clear();
  location.reload();
});
for (const name of resources)
  $("tabs").append(
    button(name, async () => {
      resource = name;
      await load();
    }),
  );
$("search").addEventListener("input", applyFilters);
$("filter").addEventListener("change", applyFilters);
$("clear-filters").addEventListener("click", () => {
  $("search").value = "";
  $("filter").value = "";
  applyFilters();
});
$("add").addEventListener("click", async () => {
  const fields = editFields(resource);
  const values = await actionDialog({
    title: `Add ${itemName(resource)}`,
    description: `Create a new ${itemName(resource)} for the marketplace.`,
    submitLabel: "Add item",
    fields,
  });
  if (!values) return;
  try {
    await api(`admin/${resource}/`, "POST", fieldValues(fields, values));
    await refresh();
  } catch (error) {
    feedback(error);
  }
});
$("create-staff").addEventListener("click", () => {
  $("staff-form").reset();
  $("staff-feedback").hidden = true;
  $("staff-dialog").showModal();
});
$("cancel-staff").addEventListener("click", () => $("staff-dialog").close());
$("staff-form").addEventListener("submit", async (event) => {
  event.preventDefault();
  feedback();
  const form = event.currentTarget;
  const submit = form.querySelector('[type="submit"]');
  submit.disabled = true;
  try {
    await api("admin/staff/", "POST", Object.fromEntries(new FormData(form)));
    $("staff-dialog").close();
    form.reset();
    await refresh();
    feedback("Staff account created.", "success");
  } catch (error) {
    $("staff-feedback").textContent = error.message || String(error);
    $("staff-feedback").hidden = false;
  } finally {
    submit.disabled = false;
  }
});
if (sessionStorage.getItem("access"))
  enter().catch((error) => {
    sessionStorage.clear();
    feedback(error);
  });
