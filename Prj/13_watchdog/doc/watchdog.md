# Watchdog

```
This chapter is based on the projectlet :

- 13_watchdog

```

## Projectlet Goals

As the design of embedded systems grows to support ever more complex needs, the limitations of testing become apparent. Performance and behaviour of algorithms vary resulting in not meeting the timing targets or completion targets. In extreme cases, an errant task (or thread) may get locked in a **tight loop**; multiple tasks may endup in a **deadlock**. A common approach to deal with such scenarios is to implement a **watchdog**.

Conceptually every task registers its healthy operation periodically. The predetermined expected cadence is measured against reality and when the specification is not met, an appropriate annunciation is recorded so designers can analyze the background. The registration process may be an inter task message for internal watchdogs. Scaled up to a larger system, external watchdogs are employed with the registration involving toggling **GPIO** points or similar.

In this projectlet our toolkit is enhanced to include a package to enable such monitoring and a somewhat trivial application exercising the facility.

### The roadmap 

The following highlevel architecture incorporates a **registry** and application tasks report their health periodically. A count is kept of misses or delayed reporting and after a specified number of misses are observed, it is concluded that a deadlock or a tight loop is preventing all the tasks operating to specifications.

![Watchdog architecture](watchdog.png "Simple internal watchdog")

In this architecture, the failure is annunciated by a blinking LED.

## The Design

Most microcontrollers provide an Internal hardware watchdog; this projectlet wraps the functionality through the following interface:

{{< include ../.codemd/wdintf.md >}}

An automatic reset as typically supported by the internal watchdog may not provide adequate diagnostics and hence the wrapper above takes the approach to simply annunciate with an LED blinking. 

The **Retire** operation designed for ephemeral tasks is somewhat uncommon but provides some flexibility.

### Registration

Each task of an application registers itself in the registry using its **task id** as follows:

{{< include ../.codemd/taskregister.md >}}

Once registered, the task is expected to **bark** or indicate its health periodically. The task is responsible for registering itself in this design though it is conceivable to derive the list of tasks from the system.

### Monitoring

The **registry** of tasks and their periodic reports are monitored by ***as expected*** an independent task **Monitor**. When number of misses exceeds the threshold, the failure is annunciated with a blinking LED. Optionally, the controller is reset using the Internal Watchdog.

{{< include ../.codemd/wdmonitor.md >}}

### Application

To incorporate the design in any application, the application includes the **package** as shown:

{{< include ../.codemd/appwdenable.md >}}

The tasks of the application patterned after **Barker** just **barks** to indicate its health. For illustrative purposes in this example, barking stops resulting in blinking lights!

{{< include ../.codemd/barker.md >}}
