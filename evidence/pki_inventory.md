# PKI inventory - 2026-11-26T09:18:45Z

Issuing CA database (V=valid, R=revoked, E=expired):
```
V	270224091845Z		1000	unknown	/O=Maple Lab/CN=app.maple.local
V	261201091845Z		1001	unknown	/O=Maple Lab/CN=payments-api.maple.local
V	261124091845Z		1002	unknown	/O=Maple Lab/CN=legacy-portal.maple.local
R	270224091845Z	261126091845Z,keyCompromise	1003	unknown	/O=Maple Lab/CN=old-intranet.maple.local
```

CRL:
```
Certificate Revocation List (CRL):
        Version 2 (0x1)
        Signature Algorithm: sha256WithRSAEncryption
        Issuer: C=CA, O=Maple Lab, CN=Maple Lab Issuing CA 1
        Last Update: Nov 26 09:18:45 2026 GMT
        Next Update: Dec 26 09:18:45 2026 GMT
        CRL extensions:
            X509v3 CRL Number: 
                4096
Revoked Certificates:
    Serial Number: 1003
        Revocation Date: Nov 26 09:18:45 2026 GMT
        CRL entry extensions:
            X509v3 CRL Reason Code: 
                Key Compromise
    Signature Algorithm: sha256WithRSAEncryption
    Signature Value:
        54:a4:a0:14:f8:52:8d:d8:f6:37:6e:fd:c9:d7:38:6d:9f:07:
        e7:ba:a5:5a:ee:b6:24:bf:de:8d:a9:b5:67:85:95:96:e4:70:
        6a:3f:47:46:1d:cd:73:e7:32:a3:8f:ba:bf:fe:9c:e3:c9:41:
        e1:cd:12:a0:24:ad:da:c0:ee:86:ae:13:1d:3a:5e:05:42:5f:
        00:eb:5d:30:1c:a8:15:f8:af:32:ba:3d:f4:e9:66:b7:fe:48:
        35:9a:b8:5b:39:71:22:41:bc:e6:92:14:eb:82:f2:97:67:8c:
        61:19:00:ab:a2:6d:b3:ff:3f:99:88:41:d2:2f:0b:69:71:9d:
        20:05:bd:f0:f2:d8:6b:f9:65:72:f2:86:49:93:bb:fc:b2:00:
```
