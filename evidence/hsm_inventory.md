# HSM key inventory - 2026-11-26T09:18:45Z

```
Slot 1878226676
    Slot info:
        Serial number:    b099d1f7eff376f4
        Initialized:      yes
        Label:            maple-token                     
Slot 1
    Slot info:
        Serial number:                    
        Initialized:      no
        Label:                                            

Private Key Object; RSA 
  label:      maple-signing-key-v2
  ID:         02
  Usage:      decrypt, sign, signRecover, unwrap
  Access:     sensitive, always sensitive, never extractable, local
  uri:        pkcs11:model=SoftHSM%20v2;manufacturer=SoftHSM%20project;serial=b099d1f7eff376f4;token=maple-token;id=%02;object=maple-signing-key-v2;type=private
Private Key Object; RSA 
  label:      maple-signing-key-v1
  ID:         01
  Usage:      decrypt, sign, signRecover, unwrap
  Access:     sensitive, always sensitive, never extractable, local
  uri:        pkcs11:model=SoftHSM%20v2;manufacturer=SoftHSM%20project;serial=b099d1f7eff376f4;token=maple-token;id=%01;object=maple-signing-key-v1;type=private
Public Key Object; RSA 2048 bits
  label:      maple-signing-key-v1
  ID:         01
  Usage:      encrypt, verify, verifyRecover, wrap
  Access:     local
  uri:        pkcs11:model=SoftHSM%20v2;manufacturer=SoftHSM%20project;serial=b099d1f7eff376f4;token=maple-token;id=%01;object=maple-signing-key-v1;type=public
Public Key Object; RSA 2048 bits
  label:      maple-signing-key-v2
  ID:         02
  Usage:      encrypt, verify, verifyRecover, wrap
  Access:     local
  uri:        pkcs11:model=SoftHSM%20v2;manufacturer=SoftHSM%20project;serial=b099d1f7eff376f4;token=maple-token;id=%02;object=maple-signing-key-v2;type=public
Secret Key Object; AES length 32
  label:      maple-dek-v1
  ID:         10
  Usage:      encrypt, decrypt, sign, verify, wrap, unwrap
  Access:     sensitive, always sensitive, never extractable, local
  uri:        pkcs11:model=SoftHSM%20v2;manufacturer=SoftHSM%20project;serial=b099d1f7eff376f4;token=maple-token;id=%10;object=maple-dek-v1;type=secret-key
```
