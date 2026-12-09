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

function hasRole(...roles) {
  const role = currentUser?.admin_role || "super_admin";
  return role === "super_admin" || roles.includes(role);
}
function feedback(error) {
  $("feedback").textContent = error?.message || "";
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
async function metrics() {
  const data = await api("analytics/");
  $("metrics").replaceChildren();
  for (const [key, value] of Object.entries(data)) {
    const item = document.createElement("span");
    item.textContent = `${key.replaceAll("_", " ")}: ${value}`;
    $("metrics").append(item);
  }
}
async function load() {
  feedback();
  const data = await api(`admin/${resource}/`);
  $("heading").textContent = resource[0].toUpperCase() + resource.slice(1);
  const note = $("resource-note");
  note.hidden = resource !== "commissions";
  note.textContent =
    "Set a due date for an individual business. Unset dates use the standard daily deadline.";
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
  document.querySelector("#commission-settings")?.remove();
  const settingsButton =
    resource === "commissions" && canFinance
      ? button("Commission settings", async () => {
          const settings = await api("admin/commission/settings/");
          const rate = prompt("Commission percentage", settings.rate_percent);
          if (rate == null) return;
          const daily_deadline = prompt(
            "Daily deadline (HH:MM)",
            settings.daily_deadline,
          );
          if (daily_deadline == null) return;
          const timezone = prompt("IANA time zone", settings.timezone);
          if (timezone == null) return;
          await api("admin/commission/settings/", "PATCH", {
            rate_percent: Number(rate),
            daily_deadline,
            timezone,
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
            ...(resource === "commissions" ? ["due_at"] : []),
          ].includes(k),
      )
    : ["id"];
  $("columns").replaceChildren();
  const heading = document.createElement("tr");
  for (const key of [...keys, "Actions"]) {
    const th = document.createElement("th");
    th.textContent = key.replaceAll("_", " ");
    heading.append(th);
  }
  $("columns").append(heading);
  $("records").replaceChildren();
  for (const row of data.results) {
    const tr = document.createElement("tr");
    for (const key of keys) {
      const td = document.createElement("td");
      td.textContent =
        typeof row[key] === "object" && row[key] != null
          ? JSON.stringify(row[key])
          : key === "commission_due_date" && !row[key]
            ? "Standard deadline"
            : String(row[key] ?? "");
      tr.append(td);
    }
    const actions = document.createElement("td");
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
          const resolution = prompt("Resolution notes", row.resolution);
          if (resolution == null) return;
          await api(`admin/reports/${row.id}/`, "PATCH", {
            resolved: !Boolean(row.resolved),
            resolution,
          });
          await refresh();
        }),
      );
    if (resource === "promotions" && canFinance) {
      if (row.status === "pending")
        actions.append(
          button("Confirm received payment", async () => {
            if (
              !confirm("Has payment been received and independently verified?")
            )
              return;
            await api(`admin/promotions/${row.id}/confirm/`, "POST", {
              confirm: true,
            });
            await refresh();
          }),
        );
      if (row.status !== "cancelled")
        actions.append(
          button("Cancel", async () => {
            if (!confirm("Cancel this promotion?")) return;
            await api(`admin/promotions/${row.id}/cancel/`, "POST", {});
            await refresh();
          }),
        );
    }
    if (resource === "commissions" && canFinance && Number(row.balance) > 0) {
      actions.append(
        button("Record and approve payment", async () => {
          const amount = prompt("Amount received (BDT)", row.balance);
          if (amount == null) return;
          const reference = prompt("External payment reference / receipt", "");
          if (reference == null || !reference.trim()) return;
          if (
            !confirm(
              `Confirm receipt and approve BDT ${amount} for ${row.business_name}?`,
            )
          )
            return;
          await api(
            `admin/commissions/${row.professional_id}/payments/`,
            "POST",
            {
              amount: Number(amount),
              reference,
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
          }),
        );
    }
    if (["categories", "areas", "packages"].includes(resource) && canSuper)
      actions.append(
        button("Edit", async () => {
          const fields =
            resource === "categories"
              ? ["name", "icon", "active"]
              : resource === "areas"
                ? ["name", "city", "latitude", "longitude"]
                : ["name", "days", "price", "active"];
          const values = {};
          for (const key of fields) {
            const answer = prompt(key, String(row[key]));
            if (answer == null) return;
            values[key] =
              key === "active"
                ? ["true", "1"].includes(answer)
                : ["days", "latitude", "longitude"].includes(key)
                  ? Number(answer)
                  : answer;
          }
          await api(`admin/${resource}/${row.id}/`, "PATCH", values);
          await refresh();
        }),
      );
    tr.append(actions);
    $("records").append(tr);
  }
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
$("add").addEventListener("click", async () => {
  const fields =
    resource === "categories"
      ? ["name", "icon"]
      : resource === "areas"
        ? ["name", "city", "latitude", "longitude"]
        : ["name", "days", "price"];
  const values = {};
  for (const key of fields) {
    const answer = prompt(key);
    if (answer == null) return;
    values[key] = ["days", "latitude", "longitude"].includes(key)
      ? Number(answer)
      : answer;
  }
  try {
    await api(`admin/${resource}/`, "POST", values);
    await refresh();
  } catch (error) {
    feedback(error);
  }
});
if (sessionStorage.getItem("access"))
  enter().catch((error) => {
    sessionStorage.clear();
    feedback(error);
  });
