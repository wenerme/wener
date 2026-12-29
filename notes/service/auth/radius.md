---
title: RADIUS
tags:
  - Service
  - Auth
  - Network
  - RADIUS
---

# RADIUS

Remote Authentication Dial-In User Service (RADIUS) is a networking protocol, operating on port 1812 that provides centralized Authentication, Authorization, and Accounting (AAA or Triple A) management for users who connect and use a network service.

- Often used by Internet service providers (ISPs) and enterprises to manage access to the Internet or internal networks, wireless networks, and integrated email services.
- May incorporate modems, digital subscriber line (DSL), access points, virtual private networks (VPNs), network ports, web servers, etc.
- RADIUS is often the back-end of choice for 802.1X authentication as well.

## Resources

- 参考
  - [FreeRADIUS/freeradius-server](https://github.com/FreeRADIUS/freeradius-server)
    - GPL-2.0, C
    - 可配置的 RADIUS 服务端，用于集中认证、授权和计费；部署时看正式发行版，`master` 的 v4 开发代码不等于稳定发行版。
- [FreeRADIUS Technical Guide](https://networkradius.com/doc/FreeRADIUS%20Technical%20Guide.pdf)
- [FreeRADIUS](https://freeradius.org/)
- [How RADIUS Server Authentication Works](https://www.watchguard.com/help/docs/help-center/en-US/Content/en-US/Fireware/authentication/radius_how_works_c.html)
