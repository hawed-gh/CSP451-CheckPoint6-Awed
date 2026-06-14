# CK6 Reflection — Hussein Awed (hawed)

## Question 1
We used a subnet-level NSG instead of a NIC-level NSG because it protects every
VM in the subnet automatically. If another VM gets added to the same subnet later,
it gets the same rules without any extra work. A NIC-level NSG would make sense
as an extra layer if one specific VM needed different rules from the rest. For
example, if I had a database VM in the same subnet that should not accept any
HTTP traffic at all, I would add a NIC-level NSG on just that VM to block port
80, even though the subnet NSG allows it.

## Question 2
An implicit dependency is when ARM figures out the order automatically because
one resource uses resourceId() or reference() to point at another. In my
template, the NIC uses resourceId() to reference the VNet subnet and the public
IP, so ARM knows those two must exist before it creates the NIC. An explicit
dependency uses dependsOn. I used dependsOn on the VNet resource pointing to the
NSG, because the subnet property references the NSG by ID but ARM does not always
detect that as a dependency automatically, so I added it manually to be safe.

## Question 3
If you deploy the same template twice with the same parameters, Azure does not
create duplicate resources. ARM compares what the template describes to what
already exists in the resource group. If a resource already matches, ARM leaves
it alone. If something changed in the template, ARM updates just that part. This
is called idempotency. It is different from running a Bash script twice, where a
second run might try to create something that already exists and fail with an
error. With ARM you can safely redeploy to fix drift or update config.

## Question 4
Standard SKU public IPs are required here because they support static allocation
and work with availability zones, which Basic SKU does not. The bigger security
difference is the default behavior. Basic SKU IPs allow all inbound traffic by
default unless you block it. Standard SKU IPs deny all inbound traffic by default
— nothing gets in unless the NSG explicitly allows it. This means even if I
forgot to attach an NSG, the Standard IP would still block everything, which
reduces the risk of accidental exposure.

## Question 5
First I would check if the VM is actually running with az vm get-instance-view
to rule out a stopped VM. Then I would look at the NSG rules in the portal or
CLI to confirm the Allow-HTTP rule on port 80 exists and is attached to the
correct subnet. Next I would SSH into the VM and run systemctl status nginx to
check if NGINX is running. If it is stopped I would run systemctl start nginx.
If NGINX is running but the page still does not load, I would check if it is
actually listening on port 80 with ss -tlnp | grep :80. If cloud-init never
finished installing NGINX, I would check the log at
/var/log/cloud-init-output.log to see what went wrong.
