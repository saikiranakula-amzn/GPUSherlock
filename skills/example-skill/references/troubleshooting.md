# Troubleshooting

## Connection Refused

```
Error: connect ECONNREFUSED 127.0.0.1:8080
```

Causes:

- Service is not running
- Wrong port configured
- Firewall blocking the connection

Fix:

```bash
# Check if service is running
systemctl status my-service

# Restart if needed
systemctl restart my-service
```

## Permission Denied

```
PermissionError: Access denied
```

Causes:

- Missing permissions
- Resource policy blocking access
- Wrong credentials configured

Fix:

- Verify the user/role has the required permissions
- Check resource-based policies

## Timeout

```
TimeoutError: Connection timed out after 30000ms
```

Causes:

- Firewall missing inbound/outbound rules
- No route to the target
- DNS resolution failure

Fix:

```bash
# Check firewall rules
sudo iptables -L -n

# Check route table
ip route show

# Test DNS
nslookup <hostname>
```
