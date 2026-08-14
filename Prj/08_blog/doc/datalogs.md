# Data Logging

```
This chapter is based on the projectlet:

- 08_blog

```

## Projectlet Goals

Thus far the projectlets depended on somewhat informal means of communications ie text based logging. As the applications grow in size and scope, we will find dedicated compute engines performing a small set of related tasks, several of them collaborating to achieve the overall system objective. An insulin delivery device for example may deploy a dedicated pump driver to deliver insulin while using another to interact with the user. In such applications text based communications is no longer adequate and the designs have to resort to binary formats. With text based logging, precious cycles have to be expended to convert raw data to a text form - usually requiring more space. A floating point variable representing say flow rate is typically 32 bits in raw form while converted to text could be much larger.

In this projectlet, we convert the USART based framework used earlier for logging into a binary data communication framework and use this to transmit the onboard sensor data digitized and transmitted to a host.

### Protocol for binary data communications

Having taken the road to binary transmission, we now face a whole new set of design decisions. Particularly as the applications grow in size and scope, so do the development teams and the need to implement a disciplined approach is paramount. 

A review of [the blog post](https://www.beningo.com/embedded-serial-communication-protobuf/) will be very beneficial.

In this projectlet, we adapt the [nanoprotobuf](https://github.com/nanopb/nanopb) library, being a lightweight implementation of the **protobuf** framework.

### Data Integrity, Framing and Synchronization

The objective for this projectlet is to integrate the **nanoprotobuf** library and the USART framework to achieve data transmission. The receiver is assumed to be a high level platform such as **linux** and a simple utility is developed for illustrative purposes. Complications of framing, and a full featured interaction framework is left for a future projectlet. 

### Basic Approach

## Implementation

### Toolkit Support


## Development Insights

While USARTs are used in this projectlet, systems are just as likely to use I2C, SPI or even Ethernet as the physical and datalink layer disciplines. **nanoprotobuf** is of course agnostic and thus will grow with us. USARTs pose a particular challenge of synchronization ie the different controllers may start and stop independently and there has to be enough hints in the transport protocol to be able to identify the start and end of a ***packet***. This projectlet again glossed over such complications for a simple solution leaving a more robust design for later.

For integrity this projectlet implements a checksum algorithm which again is not robust enough for safety critical applications. A **CRC** of 16 or even 32 bits might be needed if not a whole **hash** such as **md5**. Of course if **TCP/IP** is a choice - the data integrity concerns are correspondingly reduced.