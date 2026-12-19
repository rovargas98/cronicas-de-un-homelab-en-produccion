# Redes, NAT/CGNAT, Zero Trust y Seguridad de Contenedores (NIST SP 800-207, NIST SP 800-190 y Tailscale NAT Traversal)

> Fuentes oficiales de dominio público / abiertas: NIST SP 800-207, NIST SP 800-190 y guía técnica de Tailscale sobre NAT traversal / CGNAT / DERP.


<!-- source: NIST.SP.800-207 (Zero Trust Architecture, Public Domain) -->

NIST Special Publication 800-207

Zero Trust Architecture

Scott Rose
Oliver Borchert
Stu Mitchell
Sean Connelly

This publication is available free of charge from:
https://doi.org/10.6028/NIST.SP.800-207

C O M P U T E R

S E C U R I T Y

NIST Special Publication 800-207

Zero Trust Architecture
Scott Rose
Oliver Borchert
Advanced Network Technologies Division
Information Technology Laboratory
Stu Mitchell
Stu2Labs
Stafford, VA
Sean Connelly
Cybersecurity & Infrastructure Security Agency
Department of Homeland Security
This publication is available free of charge from:
https://doi.org/10.6028/NIST.SP.800-207
August 2020

U.S. Department of Commerce

Wilbur L. Ross, Jr., Secretary

National Institute of Standards and Technology
Walter Copan, NIST Director and Under Secretary of Commerce for Standards and Technology

Authority
This publication has been developed by NIST in accordance with its statutory responsibilities under the
Federal Information Security Modernization Act (FISMA) of 2014, 44 U.S.C. § 3551 et seq., Public Law
(P.L.) 113-283. NIST is responsible for developing information security standards and guidelines, including
minimum requirements for federal information systems, but such standards and guidelines shall not apply
to national security systems without the express approval of appropriate federal officials exercising policy
authority over such systems. This guideline is consistent with the requirements of the Office of Management
and Budget (OMB) Circular A-130.
Nothing in this publication should be taken to contradict the standards and guidelines made mandatory and
binding on federal agencies by the Secretary of Commerce under statutory authority. Nor should these
guidelines be interpreted as altering or superseding the existing authorities of the Secretary of Commerce,
Director of the OMB, or any other federal official. This publication may be used by nongovernmental
organizations on a voluntary basis and is not subject to copyright in the United States. Attribution would,
however, be appreciated by NIST.
National Institute of Standards and Technology Special Publication 800-207
Natl. Inst. Stand. Technol. Spec. Publ. 800-207, 59 pages (August 2020)
CODEN: NSPUE2
This publication is available free of charge from:
https://doi.org/10.6028/NIST.SP.800-207
Certain commercial entities, equipment, or materials may be identified in this document in order to describe an
experimental procedure or concept adequately. Such identification is not intended to imply recommendation or
endorsement by NIST, nor is it intended to imply that the entities, materials, or equipment are necessarily the best
available for the purpose.
There may be references in this publication to other publications currently under development by NIST in accordance
with its assigned statutory responsibilities. The information in this publication, including concepts and methodologies,
may be used by federal agencies even before the completion of such companion publications. Thus, until each
publication is completed, current requirements, guidelines, and procedures, where they exist, remain operative. For
planning and transition purposes, federal agencies may wish to closely follow the development of these new
publications by NIST.
Organizations are encouraged to review all draft publications during public comment periods and provide feedback to
NIST. Many NIST cybersecurity publications, other than the ones noted above, are available at
https://csrc.nist.gov/publications.

Comments on this publication may be submitted to:
National Institute of Standards and Technology
Attn: Advanced Network Technologies Division, Information Technology Laboratory
100 Bureau Drive (Mail Stop 8920) Gaithersburg, MD 20899-8920
Email: zerotrust-arch@nist.gov

All comments are subject to release under the Freedom of Information Act (FOIA).

ZERO TRUST ARCHITECTURE

Reports on Computer Systems Technology

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The Information Technology Laboratory (ITL) at the National Institute of Standards and
Technology (NIST) promotes the U.S. economy and public welfare by providing technical
leadership for the Nation’s measurement and standards infrastructure. ITL develops tests, test
methods, reference data, proof of concept implementations, and technical analyses to advance the
development and productive use of information technology. ITL’s responsibilities include the
development of management, administrative, technical, and physical standards and guidelines for
the cost-effective security and privacy of other than national security-related information in federal
information systems. The Special Publication 800-series reports on ITL’s research, guidelines, and
outreach efforts in information system security, and its collaborative activities with industry,
government, and academic organizations.
Abstract
Zero trust (ZT) is the term for an evolving set of cybersecurity paradigms that move defenses
from static, network-based perimeters to focus on users, assets, and resources. A zero trust
architecture (ZTA) uses zero trust principles to plan industrial and enterprise infrastructure and
workflows. Zero trust assumes there is no implicit trust granted to assets or user accounts based
solely on their physical or network location (i.e., local area networks versus the internet) or based
on asset ownership (enterprise or personally owned). Authentication and authorization (both
subject and device) are discrete functions performed before a session to an enterprise resource is
established. Zero trust is a response to enterprise network trends that include remote users, bring
your own device (BYOD), and cloud-based assets that are not located within an enterpriseowned network boundary. Zero trust focuses on protecting resources (assets, services,
workflows, network accounts, etc.), not network segments, as the network location is no longer
seen as the prime component to the security posture of the resource. This document contains an
abstract definition of zero trust architecture (ZTA) and gives general deployment models and use
cases where zero trust could improve an enterprise’s overall information technology security
posture.
Keywords
architecture; cybersecurity; enterprise; network security; zero trust.

ZERO TRUST ARCHITECTURE

Acknowledgments
This document is the product of a collaboration between multiple federal agencies and is
overseen by the Federal CIO Council. The architecture subgroup is responsible for development
of this document, but there are specific individuals who deserve recognition. These include Greg
Holden, project manager of the Federal CIO Council ZTA project; Alper Kerman, project
manager for the NIST/National Cybersecurity Center of Excellence ZTA effort; and Douglas
Montgomery.
Audience
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

This document is intended to describe zero trust for enterprise security architects. It is meant to
aid understanding of zero trust for civilian unclassified systems and provide a road map to
migrate and deploy zero trust security concepts to an enterprise environment. Agency
cybersecurity managers, network administrators, and managers may also gain insight into zero
trust and ZTA from this document. It is not intended to be a single deployment plan for ZTA as
an enterprise will have unique business use cases and data assets that require safeguards. Starting
with a solid understanding of the organization’s business and data will result in a strong
approach to zero trust.
Trademark Information
All registered trademarks or trademarks belong to their respective organizations.

ZERO TRUST ARCHITECTURE

Patent Disclosure Notice
NOTICE: The Information Technology Laboratory (ITL) has requested that holders of patent claims
whose use may be required for compliance with the guidance or requirements of this publication
disclose such patent claims to ITL. However, holders of patents are not obligated to respond to ITL
calls for patents and ITL has not undertaken a patent search in order to identify which, if any,
patents may apply to this publication.
Following the ITL call for the identification of patent claims whose use may be required for
compliance with the guidance or requirements of this publication, notice of one or more such claims
has been received.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

By publication, no position is taken by ITL with respect to the validity or scope of any patent claim or
of any rights in connection therewith. The known patent holder(s) has (have), however, provided to
NIST a letter of assurance stating either (1) a general disclaimer to the effect that it does (they do)
not hold and does (do) not currently intend holding any essential patent claim(s), or (2) that it (they)
will negotiate royalty-free or royalty-bearing licenses with other parties on a demonstrably
nondiscriminatory basis with reasonable terms and conditions.
Details may be obtained from zerotrust-arch@nist.gov.
No representation is made or implied that this is the only license that may be required to avoid
patent infringement in the use of this publication.

ZERO TRUST ARCHITECTURE

Table of Contents

Introduction ............................................................................................................ 1
1.1 History of Zero Trust Efforts Related to Federal Agencies .............................. 2
1.2 Structure of This Document ............................................................................ 2

Zero Trust Basics ................................................................................................... 4
2.1 Tenets of Zero Trust ....................................................................................... 6
2.2 A Zero Trust View of a Network ...................................................................... 8

Logical Components of Zero Trust Architecture................................................. 9

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

3.1 Variations of Zero Trust Architecture Approaches ........................................ 11
3.1.1 ZTA Using Enhanced Identity Governance ........................................ 11
3.1.2 ZTA Using Micro-Segmentation ......................................................... 12
3.1.3 ZTA Using Network Infrastructure and Software Defined Perimeters . 12
3.2 Deployed Variations of the Abstract Architecture .......................................... 13
3.2.1 Device Agent/Gateway-Based Deployment........................................ 13
3.2.2 Enclave-Based Deployment ............................................................... 14
3.2.3 Resource Portal-Based Deployment .................................................. 15
3.2.4 Device Application Sandboxing .......................................................... 16
3.3 Trust Algorithm.............................................................................................. 17
3.3.1 Trust Algorithm Variations .................................................................. 19
3.4 Network/Environment Components .............................................................. 21
3.4.1 Network Requirements to Support ZTA .............................................. 21

Deployment Scenarios/Use Cases ..................................................................... 23
4.1 Enterprise with Satellite Facilities.................................................................. 23
4.2 Multi-cloud/Cloud-to-Cloud Enterprise .......................................................... 24
4.3 Enterprise with Contracted Services and/or Nonemployee Access .............. 25
4.4 Collaboration Across Enterprise Boundaries ................................................ 26
4.5 Enterprise with Public- or Customer-Facing Services ................................... 27

Threats Associated with Zero Trust Architecture ............................................. 28
5.1 Subversion of ZTA Decision Process............................................................ 28
5.2 Denial-of-Service or Network Disruption ....................................................... 28
5.3 Stolen Credentials/Insider Threat ................................................................. 29
5.4 Visibility on the Network ................................................................................ 29

ZERO TRUST ARCHITECTURE

5.5 Storage of System and Network Information ................................................ 30
5.6 Reliance on Proprietary Data Formats or Solutions ...................................... 30
5.7 Use of Non-person Entities (NPE) in ZTA Administration ............................. 30
6 Zero Trust Architecture and Possible Interactions with Existing Federal
Guidance ...................................................................................................................... 32
6.1 ZTA and NIST Risk Management Framework .............................................. 32
6.2 Zero Trust and NIST Privacy Framework...................................................... 32

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

6.3 ZTA and Federal Identity, Credential, and Access Management Architecture
6.4 ZTA and Trusted Internet Connections 3.0 ................................................... 33
6.5 ZTA and EINSTEIN (NCPS – National Cybersecurity Protection System) ... 34
6.6 ZTA and DHS Continuous Diagnostics and Mitigations (CDM) Program ...... 34
6.7 ZTA, Cloud Smart, and the Federal Data Strategy ....................................... 35

Migrating to a Zero Trust Architecture ............................................................... 36
7.1 Pure Zero Trust Architecture ......................................................................... 36
7.2 Hybrid ZTA and Perimeter-Based Architecture ............................................. 36
7.3 Steps to Introducing ZTA to a Perimeter-Based Architected Network........... 37
7.3.1 Identify Actors on the Enterprise ........................................................ 38
7.3.2 Identify Assets Owned by the Enterprise ............................................ 38
7.3.3 Identify Key Processes and Evaluate Risks Associated with Executing
Process ......................................................................................................... 39
7.3.4 Formulating Policies for the ZTA Candidate ....................................... 39
7.3.5 Identifying Candidate Solutions .......................................................... 40
7.3.6 Initial Deployment and Monitoring ...................................................... 40
7.3.7 Expanding the ZTA ............................................................................. 41

References ................................................................................................................... 42
List of Appendices
Appendix A— Acronyms ............................................................................................ 45
Appendix B— Identified Gaps in the Current State-of-the-Art in ZTA .................... 46
B.1 Technology Survey ....................................................................................... 46
B.2 Gaps that Prevent an Immediate Move to ZTA ............................................. 47
B.2.1 Lack of Common Terms for ZTA Design, Planning, and Procurement47
B.2.2 Perception that ZTA Conflicts with Existing Federal Cybersecurity

ZERO TRUST ARCHITECTURE

Policies .......................................................................................................... 47
B.3 Systemic Gaps that Impact ZTA ................................................................... 47
B.3.3 Standardization of Interfaces Between Components .......................... 47
B.3.4 Emerging Standards that Address Overreliance on Proprietary APIs. 48
B.4 Knowledge Gaps in ZTA and Future Areas of Research .............................. 48
B.4.5 Attacker Response to ZTA ................................................................. 49
B.4.6 User Experience in a ZTA Environment ............................................. 49
B.4.7 Resilience of ZTA to Enterprise and Network Disruption .................... 49
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

B.5 References ................................................................................................... 50
List of Figures
Figure 1: Zero Trust Access ............................................................................................ 5
Figure 2: Core Zero Trust Logical Components .............................................................. 9
Figure 3: Device Agent/Gateway Model ........................................................................ 14
Figure 4: Enclave Gateway Model ................................................................................ 15
Figure 5: Resource Portal Model ................................................................................... 16
Figure 6: Application Sandboxes ................................................................................... 17
Figure 7: Trust Algorithm Input ...................................................................................... 18
Figure 8: Enterprise with Remote Employees ............................................................... 24
Figure 9: Multi-cloud Use Case ..................................................................................... 24
Figure 10: Enterprise with Nonemployee Access .......................................................... 25
Figure 11: Cross-Enterprise Collaboration .................................................................... 26
Figure 12: ZTA Deployment Cycle ................................................................................ 37
List of Tables
Table B-1: Summary of Identified Deployment Gaps .................................................... 46

ZERO TRUST ARCHITECTURE

Introduction

A typical enterprise’s infrastructure has grown increasingly complex. A single enterprise may
operate several internal networks, remote offices with their own local infrastructure, remote
and/or mobile individuals, and cloud services. This complexity has outstripped legacy methods
of perimeter-based network security as there is no single, easily identified perimeter for the
enterprise. Perimeter-based network security has also been shown to be insufficient since once
attackers breach the perimeter, further lateral movement is unhindered.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

This complex enterprise has led to the development of a new model for cybersecurity known as
“zero trust” (ZT). A ZT approach is primarily focused on data and service protection but can and
should be expanded to include all enterprise assets (devices, infrastructure components,
applications, virtual and cloud components) and subjects (end users, applications and other nonhuman entities that request information from resources). Throughout this document, “subject”
will be used unless the section relates directly to a human end user in which “user” will be
specifically used instead of the more generic “subject.” Zero trust security models assume that an
attacker is present in the environment and that an enterprise-owned environment is no
different—or no more trustworthy—than any nonenterprise-owned environment. In this new
paradigm, an enterprise must assume no implicit trust and continually analyze and evaluate the
risks to its assets and business functions and then enact protections to mitigate these risks. In
zero trust, these protections usually involve minimizing access to resources (such as data and
compute resources and applications/services) to only those subjects and assets identified as
needing access as well as continually authenticating and authorizing the identity and security
posture of each access request.
A zero trust architecture (ZTA) is an enterprise cybersecurity architecture that is based on zero
trust principles and designed to prevent data breaches and limit internal lateral movement. This
publication discusses ZTA, its logical components, possible deployment scenarios, and threats. It
also presents a general road map for organizations wishing to migrate to a zero trust design
approach and discusses relevant federal policies that may impact or influence a zero trust
architecture.
ZT is not a single architecture but a set of guiding principles for workflow, system design and
operations that can be used to improve the security posture of any classification or sensitivity
level [FIPS199]. Transitioning to ZTA is a journey concerning how an organization evaluates
risk in its mission and cannot simply be accomplished with a wholesale replacement of
technology. That said, many organizations already have elements of a ZTA in their enterprise
infrastructure today. Organizations should seek to incrementally implement zero trust principles,
process changes, and technology solutions that protect their data assets and business functions by
use case. Most enterprise infrastructures will operate in a hybrid zero trust/perimeter-based mode
while continuing to invest in IT modernization initiatives and improve organization business
processes.
Organizations need to implement comprehensive information security and resiliency practices
for zero trust to be effective. When balanced with existing cybersecurity policies and guidance,
identity and access management, continuous monitoring, and best practices, a ZTA can protect

ZERO TRUST ARCHITECTURE

against common threats and improve an organization’s security posture by using a managed risk
approach.
1.1

History of Zero Trust Efforts Related to Federal Agencies

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The concept of zero trust has been present in cybersecurity since before the term “zero trust” was
coined. The Defense Information Systems Agency (DISA) and the Department of Defense
published their work on a more secure enterprise strategy dubbed “black core” [BCORE]. Black
core involved moving from a perimeter-based security model to one that focused on the security
of individual transactions. The work of the Jericho Forum in 2004 publicized the idea of deperimeterization—limiting implicit trust based on network location and the limitations of relying
on single, static defenses over a large network segment [JERICHO]. The concepts of deperimeterization evolved and improved into the larger concept of zero trust, which was later
coined by John Kindervag 1 while at Forrester. 2 Zero trust then became the term used to describe
various cybersecurity solutions that moved security away from implied trust based on network
location and instead focused on evaluating trust on a per-transaction basis. Both private industry
and higher education have also undergone this evolution from perimeter-based security to a
security strategy based on zero trust principles.
Federal agencies have been urged to move to security based on zero trust principles for more
than a decade, building capabilities and policies such as the Federal Information Security
Modernization Act (FISMA) followed by the Risk Management Framework (RMF); Federal
Identity, Credential, and Access Management (FICAM); Trusted Internet Connections (TIC);
and Continuous Diagnostics and Mitigation (CDM) programs. All of these programs aim to
restrict data and resource access to authorized parties. When these programs were started, they
were limited by the technical capabilities of information systems. Security policies were largely
static and were enforced at large “choke points” that an enterprise could control to get the largest
effect for the effort. As technology matures, it is becoming possible to continually analyze and
evaluate access requests in a dynamic and granular fashion to a “need to access” basis to mitigate
data exposure due to compromised accounts, attackers monitoring a network, and other threats.
1.2

Structure of This Document

The rest of the document is organized as follows:
•
•

Section 2 defines ZT and ZTA and lists some assumptions when designing a ZTA for an
enterprise. This section also includes a list of the tenets of ZT design.
Section 3 documents the logical components, or building blocks, of ZT. It is possible that
unique implementations compose ZTA components differently yet serve the same logical
functionality.

1 https://go.forrester.com/blogs/next-generation-access-and-zero-trust/

2 Any mention of commercial products or services within NIST documents is for information only; it does not imply a
recommendation or endorsement by NIST.

•
•
•
•

ZERO TRUST ARCHITECTURE

Section 4 lists some possible use cases where a ZTA may make enterprise environments
more secure and less prone to successful exploitation. These include enterprises with
remote employees, cloud services, and guest networks.
Section 5 discusses threats to an enterprise using a ZTA. Many of these threats are
similar to any architected networks but may require different mitigation techniques.
Section 6 discusses how ZTA tenets fit into and/or complement existing guidance for
federal agencies.
Section 7 presents the starting point for transitioning an enterprise (such as a federal
agency) to a ZTA. This includes a description of the general steps needed to plan and
deploy applications and enterprise infrastructure that are guided by ZT tenets.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

ZERO TRUST ARCHITECTURE

Zero Trust Basics

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Zero trust is a cybersecurity paradigm focused on resource protection and the premise that trust
is never granted implicitly but must be continually evaluated. Zero trust architecture is an end-toend approach to enterprise resource and data security that encompasses identity (person and nonperson entities), credentials, access management, operations, endpoints, hosting environments,
and the interconnecting infrastructure. The initial focus should be on restricting resources to
those with a need to access and grant only the minimum privileges (e.g., read, write, delete)
needed to perform the mission. Traditionally, agencies (and enterprise networks in general) have
focused on perimeter defense and authenticated subjects are given authorized access to a broad
collection of resources once on the internal network. As a result, unauthorized lateral movement
within the environment has been one of the biggest challenges for federal agencies.
The Trusted Internet Connections (TIC) and agency perimeter firewalls provide strong internet
gateways. This helps block attackers from the internet, but the TICs and perimeter firewalls are
less useful for detecting and blocking attacks from inside the network and cannot protect subjects
outside of the enterprise perimeter (e.g., remote workers, cloud-based services, edge devices,
etc.).
An operative definition of zero trust and zero trust architecture is as follows:
Zero trust (ZT) provides a collection of concepts and ideas designed to minimize
uncertainty in enforcing accurate, least privilege per-request access decisions in
information systems and services in the face of a network viewed as compromised. Zero
trust architecture (ZTA) is an enterprise’s cybersecurity plan that utilizes zero trust
concepts and encompasses component relationships, workflow planning, and access
policies. Therefore, a zero trust enterprise is the network infrastructure (physical and
virtual) and operational policies that are in place for an enterprise as a product of a zero
trust architecture plan.
An enterprise decides to adopt zero trust as its core strategy and generate a zero trust architecture
as a plan developed with zero trust principles (see Section 2.1 below) in mind. This plan is then
deployed to produce a zero trust environment for use in the enterprise.
This definition focuses on the crux of the issue, which is the goal to prevent unauthorized access
to data and services coupled with making the access control enforcement as granular as
possible. That is, authorized and approved subjects (combination of user, application (or service),
and device) can access the data to the exclusion of all other subjects (i.e., attackers). To take this
one step further, the word “resource” can be substituted for “data” so that ZT and ZTA are about
resource access (e.g., printers, compute resources, Internet of Things [IoT] actuators) and not just
data access.
To lessen uncertainties (as they cannot be eliminated), the focus is on authentication,
authorization, and shrinking implicit trust zones while maintaining availability and minimizing
temporal delays in authentication mechanisms. Access rules are made as granular as possible to
enforce least privileges needed to perform the action in the request.

ZERO TRUST ARCHITECTURE

In the abstract model of access shown in Figure 1, a subject needs access to an enterprise
resource. Access is granted through a policy decision point (PDP) and corresponding policy
enforcement point (PEP). 3

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Figure 1: Zero Trust Access

The system must ensure that the subject is authentic and the request is valid. The PDP/PEP
passes proper judgment to allow the subject to access the resource. This implies that zero trust
applies to two basic areas: authentication and authorization. What is the level of confidence
about the subject’s identity for this unique request? Is access to the resource allowable given the
level of confidence in the subject’s identity? Does the device used for the request have the proper
security posture? Are there other factors that should be considered and that change the
confidence level (e.g., time, location of subject, subject’s security posture)? Overall, enterprises
need to develop and maintain dynamic risk-based policies for resource access and set up a
system to ensure that these policies are enforced correctly and consistently for individual
resource access requests. This means that an enterprise should not rely on implied
trustworthiness wherein if the subject has met a base authentication level (e.g., logging into an
asset), all subsequent resource requests are assumed to be equally valid.
The “implicit trust zone” represents an area where all the entities are trusted to at least the level
of the last PDP/PEP gateway. For example, consider the passenger screening model in an airport.
All passengers pass through the airport security checkpoint (PDP/PEP) to access the boarding
gates. The passengers, airport employees, aircraft crew, etc., mill about in the terminal area, and
all the individuals are considered trusted. In this model, the implicit trust zone is the boarding
area.
The PDP/PEP applies a set of controls so that all traffic beyond the PEP has a common level of
trust. The PDP/PEP cannot apply additional policies beyond its location in the flow of traffic. To
allow the PDP/PEP to be as specific as possible, the implicit trust zone must be as small as
possible.
Zero trust provides a set of principles and concepts around moving the PDP/PEPs closer to the
resource. The idea is to explicitly authenticate and authorize all subjects, assets and workflows
that make up the enterprise.

3 Part of the concepts defined in OASIS XACML 2.0 https://docs.oasis-open.org/xacml/2.0/access_control-xacml-2.0-core-spec-

os.pdf

2.1

ZERO TRUST ARCHITECTURE

Tenets of Zero Trust

Many definitions and discussions of ZT stress the concept of removing wide-area perimeter
defenses (e.g., enterprise firewalls) as a factor. However, most of these definitions continue to
define themselves in relation to perimeters in some way (such as micro-segmentation or microperimeters; see Section 3.1) as part of the functional capabilities of a ZTA. The following is an
attempt to define ZT and ZTA in terms of basic tenets that should be involved rather than what is
excluded. These tenets are the ideal goal, though it must be acknowledged that not all tenets may
be fully implemented in their purest form for a given strategy.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

A zero trust architecture is designed and deployed with adherence to the following zero trust
basic tenets:
1. All data sources and computing services are considered resources. A network may be
composed of multiple classes of devices. A network may also have small footprint
devices that send data to aggregators/storage, software as a service (SaaS), systems
sending instructions to actuators, and other functions. Also, an enterprise may decide to
classify personally owned devices as resources if they can access enterprise-owned
resources.
2. All communication is secured regardless of network location. Network location alone
does not imply trust. Access requests from assets located on enterprise-owned network
infrastructure (e.g., inside a legacy network perimeter) must meet the same security
requirements as access requests and communication from any other nonenterprise-owned
network. In other words, trust should not be automatically granted based on the device
being on enterprise network infrastructure. All communication should be done in the
most secure manner available, protect confidentiality and integrity, and provide source
authentication.
3. Access to individual enterprise resources is granted on a per-session basis. Trust in
the requester is evaluated before the access is granted. Access should also be granted with
the least privileges needed to complete the task. This could mean only “sometime
recently” for this particular transaction and may not occur directly before initiating a
session or performing a transaction with a resource. However, authentication and
authorization to one resource will not automatically grant access to a different resource.
4. Access to resources is determined by dynamic policy—including the observable state
of client identity, application/service, and the requesting asset—and may include
other behavioral and environmental attributes. An organization protects resources by
defining what resources it has, who its members are (or ability to authenticate users from
a federated community), and what access to resources those members need. For zero
trust, client identity can include the user account (or service identity) and any associated
attributes assigned by the enterprise to that account or artifacts to authenticate automated
tasks. Requesting asset state can include device characteristics such as software versions
installed, network location, time/date of request, previously observed behavior, and
installed credentials. Behavioral attributes include, but not limited to, automated subject
analytics, device analytics, and measured deviations from observed usage patterns. Policy
is the set of access rules based on attributes that an organization assigns to a subject, data
asset, or application. Environmental attributes may include such factors as requestor

ZERO TRUST ARCHITECTURE

network location, time, reported active attacks, etc. These rules and attributes are based
on the needs of the business process and acceptable level of risk. Resource access and
action permission policies can vary based on the sensitivity of the resource/data. Least
privilege principles are applied to restrict both visibility and accessibility.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

5. The enterprise monitors and measures the integrity and security posture of all
owned and associated assets. No asset is inherently trusted. The enterprise evaluates the
security posture of the asset when evaluating a resource request. An enterprise
implementing a ZTA should establish a continuous diagnostics and mitigation (CDM) or
similar system to monitor the state of devices and applications and should apply
patches/fixes as needed. Assets that are discovered to be subverted, have known
vulnerabilities, and/or are not managed by the enterprise may be treated differently
(including denial of all connections to enterprise resources) than devices owned by or
associated with the enterprise that are deemed to be in their most secure state. This may
also apply to associated devices (e.g., personally owned devices) that may be allowed to
access some resources but not others. This, too, requires a robust monitoring and
reporting system in place to provide actionable data about the current state of enterprise
resources.
6. All resource authentication and authorization are dynamic and strictly enforced
before access is allowed. This is a constant cycle of obtaining access, scanning and
assessing threats, adapting, and continually reevaluating trust in ongoing communication.
An enterprise implementing a ZTA would be expected to have Identity, Credential, and
Access Management (ICAM) and asset management systems in place. This includes the
use of multifactor authentication (MFA) for access to some or all enterprise resources.
Continual monitoring with possible reauthentication and reauthorization occurs
throughout user transactions, as defined and enforced by policy (e.g., time-based, new
resource requested, resource modification, anomalous subject activity detected) that
strives to achieve a balance of security, availability, usability, and cost-efficiency.
7. The enterprise collects as much information as possible about the current state of
assets, network infrastructure and communications and uses it to improve its
security posture. An enterprise should collect data about asset security posture, network
traffic and access requests, process that data, and use any insight gained to improve
policy creation and enforcement. This data can also be used to provide context for access
requests from subjects (see Section 3.3.1).
The above tenets attempt to be technology agnostic. For example, “user identification (ID)”
could include several factors such as username/password, certificates, and onetime password.
These tenets apply to work done within an organization or in collaboration with one or more
partner organizations and not to anonymous public or consumer-facing business processes. An
organization cannot impose internal policies on external actors (e.g., customers or general
internet users) but may be able to implement some ZT-based policies on nonenterprise users who
have a special relationship with the organization (e.g. registered customers, employee
dependents, etc.).

2.2

ZERO TRUST ARCHITECTURE

A Zero Trust View of a Network

There are some basic assumptions for network connectivity for any organization that utilizes
ZTA in network planning and deployment. Some of these assumptions apply to enterprise-owned
network infrastructure, and some apply to enterprise-owned resources operating on
nonenterprise-owned network infrastructure (e.g., public Wi-Fi or public cloud providers). These
assumptions are used to direct the formation of a ZTA. The network in an enterprise
implementing a ZTA should be developed with the ZTA tenets outlined above and with the
following assumptions.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

1. The entire enterprise private network is not considered an implicit trust zone. Assets
should always act as if an attacker is present on the enterprise network, and
communication should be done in the most secure manner available (see tenet 2 above).
This entails actions such as authenticating all connections and encrypting all traffic.
2. Devices on the network may not be owned or configurable by the enterprise. Visitors
and/or contracted services may include nonenterprise-owned assets that need network
access to perform their role. This includes bring-your-own-device (BYOD) policies that
allow enterprise subjects to use nonenterprise-owned devices to access enterprise
resources.
3. No resource is inherently trusted. Every asset must have its security posture evaluated
via a PEP before a request is granted to an enterprise-owned resource (similar to tenet 6
above for assets as well as subjects). This evaluation should be continual for as long as
the session lasts. Enterprise-owned devices may have artifacts that enable authentication
and provide a confidence level higher than the same request coming from nonenterpriseowned devices. Subject credentials alone are insufficient for device authentication to an
enterprise resource.
4. Not all enterprise resources are on enterprise-owned infrastructure. Resources
include remote enterprise subjects as well as cloud services. Enterprise-owned or managed assets may need to utilize the local (i.e., nonenterprise) network for basic
connectivity and network services (e.g., DNS resolution).
5. Remote enterprise subjects and assets cannot fully trust their local network
connection. Remote subjects should assume that the local (i.e., nonenterprise-owned)
network is hostile. Assets should assume that all traffic is being monitored and potentially
modified. All connection requests should be authenticated and authorized, and all
communications should be done in the most secure manner possible (i.e., provide
confidentiality, integrity protection, and source authentication). See the tenets of ZTA
above.
6. Assets and workflows moving between enterprise and nonenterprise infrastructure
should have a consistent security policy and posture. Assets and workloads should
retain their security posture when moving to or from enterprise-owned infrastructure.
This includes devices that move from enterprise networks to nonenterprise networks (i.e.
remote users). This also includes workloads migrating from on-premises data centers to
nonenterprise cloud instances.

ZERO TRUST ARCHITECTURE

Logical Components of Zero Trust Architecture

There are numerous logical components that make up a ZTA deployment in an enterprise. These
components may be operated as an on-premises service or through a cloud-based service. The
conceptual framework model in Figure 2 shows the basic relationship between the components
and their interactions. Note that this is an ideal model showing logical components and their
interactions. From Figure 1, the policy decision point (PDP) is broken down into two logical
components: the policy engine and policy administrator (defined below). The ZTA logical
components use a separate control plane to communicate, while application data is
communicated on a data plane (see Section 3.4).
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Figure 2: Core Zero Trust Logical Components

The component descriptions:
•

Policy engine (PE): This component is responsible for the ultimate decision to grant
access to a resource for a given subject. The PE uses enterprise policy as well as input
from external sources (e.g., CDM systems, threat intelligence services described below)
as input to a trust algorithm (see Section 3.3 for more details) to grant, deny, or revoke
access to the resource. The PE is paired with the policy administrator component. The
policy engine makes and logs the decision (as approved, or denied), and the policy
administrator executes the decision.

•

Policy administrator (PA): This component is responsible for establishing and/or
shutting down the communication path between a subject and a resource (via commands
to relevant PEPs). It would generate any session-specific authentication and
authentication token or credential used by a client to access an enterprise resource. It is
closely tied to the PE and relies on its decision to ultimately allow or deny a session. If
the session is authorized and the request authenticated, the PA configures the PEP to
allow the session to start. If the session is denied (or a previous approval is
countermanded), the PA signals to the PEP to shut down the connection. Some
implementations may treat the PE and PA as a single service; here, it is divided into its

ZERO TRUST ARCHITECTURE

two logical components. The PA communicates with the PEP when creating the
communication path. This communication is done via the control plane.
•

Policy enforcement point (PEP): This system is responsible for enabling, monitoring,
and eventually terminating connections between a subject and an enterprise resource. The
PEP communicates with the PA to forward requests and/or receive policy updates from
the PA. This is a single logical component in ZTA but may be broken into two different
components: the client (e.g., agent on a laptop) and resource side (e.g., gateway
component in front of resource that controls access) or a single portal component that acts
as a gatekeeper for communication paths. Beyond the PEP is the trust zone (see Section
2) hosting the enterprise resource.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

In addition to the core components in an enterprise implementing a ZTA, several data sources
provide input and policy rules used by the policy engine when making access decisions. These
include local data sources as well as external (i.e., nonenterprise-controlled or -created) data
sources. These can include:
•

Continuous diagnostics and mitigation (CDM) system: This gathers information about
the enterprise asset’s current state and applies updates to configuration and software
components. An enterprise CDM system provides the policy engine with the information
about the asset making an access request, such as whether it is running the appropriate
patched operating system (OS), the integrity of enterprise-approved software components
or presence of non-approved components and whether the asset has any known
vulnerabilities. CDM systems are also responsible for identifying and potentially
enforcing a subset of polices on nonenterprise devices active on enterprise infrastructure.

•

Industry compliance system: This ensures that the enterprise remains compliant with
any regulatory regime that it may fall under (e.g., FISMA, healthcare or financial
industry information security requirements). This includes all the policy rules that an
enterprise develops to ensure compliance.

•

Threat intelligence feed(s): This provides information from internal or external sources
that help the policy engine make access decisions. These could be multiple services that
take data from internal and/or multiple external sources and provide information about
newly discovered attacks or vulnerabilities. This also includes newly discovered flaws in
software, newly identified malware, and reported attacks to other assets that the policy
engine will want to deny access to from enterprise assets.

•

Network and system activity logs: This enterprise system aggregates asset logs,
network traffic, resource access actions, and other events that provide real-time (or nearreal-time) feedback on the security posture of enterprise information systems.

•

Data access policies: These are the attributes, rules, and policies about access to
enterprise resources. This set of rules could be encoded in (via management interface) or
dynamically generated by the policy engine. These policies are the starting point for
authorizing access to a resource as they provide the basic access privileges for accounts
and applications/services in the enterprise. These policies should be based on the defined
mission roles and needs of the organization.

ZERO TRUST ARCHITECTURE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

•

Enterprise public key infrastructure (PKI): This system is responsible for generating
and logging certificates issued by the enterprise to resources, subjects, services and
applications. This also includes the global certificate authority ecosystem and the Federal
PKI, 4 which may or may not be integrated with the enterprise PKI. This could also be a
PKI that is not built upon X.509 certificates.

•

ID management system: This is responsible for creating, storing, and managing
enterprise user accounts and identity records (e.g., lightweight directory access protocol
(LDAP) server). This system contains the necessary subject information (e.g., name,
email address, certificates) and other enterprise characteristics such as role, access
attributes, and assigned assets. This system often utilizes other systems (such as a PKI)
for artifacts associated with user accounts. This system may be part of a larger federated
community and may include nonenterprise employees or links to nonenterprise assets for
collaboration.

•

Security information and event management (SIEM) system: This collects securitycentric information for later analysis. This data is then used to refine policies and warn of
possible attacks against enterprise assets.

3.1

Variations of Zero Trust Architecture Approaches

There are several ways that an enterprise can enact a ZTA for workflows. These approaches vary
in the components used and in the main source of policy rules for an organization. Each
approach implements all the tenets of ZT (see Section 2.1) but may use one or two (or one
component) as the main driver of policies. A full ZT solution will include elements of all three
approaches. The approaches include enhanced identity governance–driven, logical microsegmentation, and network-based segmentation.
Certain approaches lend themselves to some use cases more than others. An organization looking
to develop a ZTA for its enterprise may find that its chosen use case and existing policies point
to one approach over others. That does not mean the other approaches would not work but rather
that other approaches may be more difficult to implement and may require more fundamental
changes to how the enterprise currently conducts business flows.
3.1.1

ZTA Using Enhanced Identity Governance

The enhanced identity governance approach to developing a ZTA uses the identity of actors as
the key component of policy creation. If it were not for subjects requesting access to enterprise
resources, there would be no need to create access polices. For this approach, enterprise resource
access policies are based on identity and assigned attributes. The primary requirement for
resource access is based on the access privileges granted to the given subject. Other factors such
as device used, asset status, and environmental factors may alter the final confidence level
calculation (and ultimate access authorization) or tailor the result in some way, such as granting
only partial access to a given data source based on network location. Individual resources or PEP
4 https://www.idmanagement.gov/topics/fpki/

ZERO TRUST ARCHITECTURE

components protecting the resource must have a way to forward requests to a policy engine
service or authenticate the subject and approve the request before granting access.
Enhanced identity governance-based approaches for enterprises are often employed using an
open network model or an enterprise network with visitor access or frequent nonenterprise
devices on the network (such as with the use case in Section 4.3 below). Network access is
initially granted to all assets but access to enterprise resources are restricted to identities with the
appropriate access privileges. There is a downside in granting basic network connectivity as
malicious actors could still attempt network reconnaissance and/or use the network to launch
denial of service attacks either internally or against a third party. Enterprises still need to monitor
and respond to such behavior before it impacts workflows.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The identity-driven approach works well with the resource portal model (see Section 3.2.3) since
device identity and status provide secondary support data to access decisions. Other models work
as well, depending on policies in place. Identity-driven approaches also work well for enterprises
that use cloud-based applications/services that may not allow for enterprise-owned or -operated
ZT security components to be used (such as many SaaS offerings). The enterprise can use the
identity of requestors to form and enforce policy on these platforms.
3.1.2

ZTA Using Micro-Segmentation

An enterprise may choose to implement a ZTA based on placing individual or groups of
resources on a unique network segment protected by a gateway security component. In this
approach, the enterprise places infrastructure devices such as intelligent switches (or routers) or
next generation firewalls (NGFWs) or special purpose gateway devices to act as PEPs protecting
each resource or small group of related resources. Alternatively (or additionally), the enterprise
may choose to implement host-based micro-segmentation using software agents (see Section
3.2.1) or firewalls on the endpoint asset(s), These gateway devices dynamically grant access to
individual requests from a client, asset or service. Depending on the model, the gateway may be
the sole PEP component or part of a multipart PEP consisting of the gateway and client-side
agent (see Section 3.2.1).
This approach applies to a variety of use cases and deployment models as the protecting device
acts as the PEP, with management of said devices acting as the PE/PA component. This
approach requires an identity governance program (IGP) to fully function but relies on the
gateway components to act as the PEP that shields resources from unauthorized access and/or
discovery.
The key necessity to this approach is that the PEP components are managed and should be able
to react and reconfigure as needed to respond to threats or change in the workflow. It is possible
to implement some features of a micro-segmented enterprise by using less advanced gateway
devices and even stateless firewalls, but the administration cost and difficulty to quickly adapt to
changes make this a very poor choice.
3.1.3

ZTA Using Network Infrastructure and Software Defined Perimeters

The last approach uses the network infrastructure to implement a ZTA. The ZTA implementation
could be achieved by using an overlay network (i.e., layer 7 but also could be set up lower of the

ZERO TRUST ARCHITECTURE

OSI network stack). These approaches are sometimes referred to as software defined perimeter
(SDP) approaches and frequently include concepts from Software Defined Networks (SDN)
[SDNBOOK] and intent-based networking (IBN) [IBNVN]. In this approach, the PA acts as the
network controller that sets up and reconfigures the network based on the decisions made by the
PE. The clients continue to request access via PEPs, which are managed by the PA component.
When the approach is implemented at the application network layer (i.e., layer 7), the most
common deployment model is the agent/gateway (see Section 3.2.1). In this implementation, the
agent and resource gateway (acting as the single PEP and configured by the PA) establish a
secure channel used for communication between the client and resource. There may be other
variations of this model, as well for cloud virtual networks, non-IP based networks, etc.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

3.2

Deployed Variations of the Abstract Architecture

All of the above components are logical components. They do not necessarily need to be unique
systems. A single asset may perform the duties of multiple logical components, and likewise, a
logical component may consist of multiple hardware or software elements to perform the tasks.
For example, an enterprise-managed PKI may consist of one component responsible for issuing
certificates for devices and another used for issuing certificates to end users, but both use
intermediate certificates issued from the same enterprise root certificate authority. In some ZT
product offerings currently available on the market, the PE and PA components are combined in
a single service.
There are several variations on deployment of selected components of the architecture that are
outlined in the sections below. Depending on how an enterprise network is set up, multiple ZTA
deployment models may be in use for different business processes in one enterprise.
3.2.1

Device Agent/Gateway-Based Deployment

In this deployment model, the PEP is divided into two components that reside on the resource or
as a component directly in front of a resource. For example, each enterprise-issued asset has an
installed device agent that coordinates connections, and each resource has a component (i.e.,
gateway) that is placed directly in front so that the resource communicates only with the
gateway, essentially serving as a proxy for the resource. The agent is a software component that
directs some (or all) traffic to the appropriate PEP in order for requests to be evaluated. The
gateway is responsible for communicating with the policy administrator and allowing only
approved communication paths configured by the policy administrator (see Figure 3).

ZERO TRUST ARCHITECTURE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Figure 3: Device Agent/Gateway Model

In a typical scenario, a subject with an enterprise-issued laptop wishes to connect to an enterprise
resource (e.g., human resources application/database). The access request is taken by the local
agent, and the request is forwarded to the policy administrator. The policy administrator and
policy engine could be an enterprise local asset or a cloud-hosted service. The policy
administrator forwards the request to the policy engine for evaluation. If the request is
authorized, the policy administrator configures a communication channel between the device
agent and the relevant resource gateway via the control plane. This may include information such
as an internet protocol (IP) address, port information, session key, or similar security artifacts.
The device agent and gateway then connect, and encrypted application/service data flows begin.
The connection between the device agent and resource gateway is terminated when the workflow
is completed or when triggered by the policy administrator due to a security event (e.g., session
time-out, failure to reauthenticate).
This model is best utilized for enterprises that have a robust device management program in
place as well as discrete resources that can communicate with the gateway. For enterprises that
heavily utilize cloud services, this is a client-server implementation of the Cloud Security
Alliance (CSA) Software Defined Perimeter (SDP) [CSA-SDP]. This model is also appropriate
for enterprises that do not want a BYOD policy in place. Access is possible only via the device
agent, which can be placed on enterprise-owned assets.
3.2.2

Enclave-Based Deployment

This deployment model is a variation of the device agent/gateway model above. In this model,
the gateway components may not reside on assets or in front of individual resources but instead
reside at the boundary of a resource enclave (e.g., on-location data center) as shown in Figure 4.
Usually, these resources serve a single business function or may not be able to communicate
directly to a gateway (e.g., legacy database system that does not have an application
programming interface [API] that can be used to communicate with a gateway). This deployment
model may also be useful for enterprises that use cloud-based micro-services for a single
business processes (e.g., user notification, database lookup, salary disbursement). In this model,
the entire private cloud is located behind a gateway.

ZERO TRUST ARCHITECTURE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Figure 4: Enclave Gateway Model

It is possible for this model to be a hybrid with the device agent/gateway model. In this model,
enterprise assets have a device agent that is used to connect to enclave gateways, but these
connections are created using the same process as the basic device agent/gateway model.
This model is useful for enterprises that have legacy applications or on-premises data centers that
cannot have individual gateways in place. The enterprise needs a robust asset and configuration
management program in place to install/configure the device agents. The downside is that the
gateway protects a collection of resources and may not be able to protect each resource
individually. This may also allow for subjects to see resources which they do not have privileges
to access.
3.2.3

Resource Portal-Based Deployment

In this deployment model, the PEP is a single component that acts as a gateway for subject
requests. The gateway portal can be for an individual resource or a secure enclave for a
collection of resources used for a single business function. One example would be a gateway
portal into a private cloud or data center containing legacy applications as shown in Figure 5.

ZERO TRUST ARCHITECTURE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Figure 5: Resource Portal Model

The primary benefit of this model over the others is that a software component does not need to
be installed on all client devices. This model is also more flexible for BYOD policies and interorganizational collaboration projects. Enterprise administrators do not need to ensure that each
device has the appropriate device agent before use. However, limited information can be inferred
from devices requesting access. This model can only scan and analyze assets and devices once
they connect to the PEP portal and may not be able to continuously monitor them for malware,
unpatched vulnerabilities, and appropriate configuration.
The main difference with this model is there is no local agent that handles requests, and so the
enterprise may not have full visibility or arbitrary control over assets as it can only see/scan them
when they connect to a portal. The enterprise may be able to employ measures such as browser
isolation to mitigate or compensate. These assets may be invisible to the enterprise between these
sessions. This model also allows attackers to discover and attempt to access the portal or attempt
a denial-of-service (DoS) attack against the portal. The portal systems should be wellprovisioned to provide availability against a DoS attack or network disruption.
3.2.4

Device Application Sandboxing

Another variation of the agent/gateway deployment model is having vetted applications or
processes run compartmentalized on assets. These compartments could be virtual machines,
containers, or some other implementation, but the goal is the same: to protect the application or
instances of applications from a possibly compromised host or other applications running on the
asset.

ZERO TRUST ARCHITECTURE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Figure 6: Application Sandboxes

In Figure 6, the subject device runs approved, vetted applications in a sandbox. The applications
can communicate with the PEP to request access to resources, but the PEP will refuse requests
from other applications on the asset. The PEP could be an enterprise local service or a cloud
service in this model.
The main advantage of this model variant is that individual applications are segmented from the
rest of the asset. If the asset cannot be scanned for vulnerabilities, these individual, sandboxed
applications may be protected from a potential malware infection on the host asset. One of the
disadvantages of this model is that enterprises must maintain these sandboxed applications for all
assets and may not have full visibility into client assets. The enterprise also needs to make sure
each sandboxed application is secure, which may require more effort than simply monitoring
devices.
3.3

Trust Algorithm

For an enterprise with a ZTA deployment, the policy engine can be thought of as the brain and
the PE’s trust algorithm as its primary thought process. The trust algorithm (TA) is the process
used by the policy engine to ultimately grant or deny access to a resource. The policy engine
takes input from multiple sources (see Section 3): the policy database with observable
information about subjects, subject attributes and roles, historical subject behavior patterns,
threat intelligence sources, and other metadata sources. The process can be grouped into broad
categories and visualized in Figure 7.

ZERO TRUST ARCHITECTURE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Figure 7: Trust Algorithm Input

In the figure, the inputs can be broken into categories based on what they provide to the trust
algorithm.
•

Access request: This is the actual request from the subject. The resource requested is the
primary information used, but information about the requester is also used. This can
include OS version, software used (e.g., does the requesting application appear on a list
of approved applications?), and patch level. Depending on these factors and the asset
security posture, access to assets might be restricted or denied.

•

Subject database: This is the “who” that is requesting access to a resource [SP800-63].
This is the set of subjects (human and processes) of the enterprise or collaborators and a
collection of subject attributes/privileges assigned. These subjects and attributes form the
basis of policies for resource access [SP800-162] [NISTIR 7987]. User identities can
include a mix of logical identity (e.g., account ID) and results of authentication checks
performed by PEPs. Attributes of identity that can be factored into deriving the
confidence level include time and geolocation. A collection of privileges given to
multiple subjects could be thought of as a role, but privileges should be assigned to a
subject on an individual basis and not simply because they may fit into a particular role in
the organization. This collection should be encoded and stored in an ID management
system and policy database. This may also include data about past observed subject
behavior in some (TA) variants (see Section 3.3.1).

•

Asset database (and observable status): This is the database that contains the known
status of each enterprise-owned (and possibly known nonenterprise/BYOD) asset
(physical and virtual, to some extent). This is compared to the observable status of the
asset making the request and can include OS version, software present, and its integrity,

ZERO TRUST ARCHITECTURE

location (network location and geolocation), and patch level. Depending on the asset state
compared with this database, access to assets might be restricted or denied.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

•

Resource requirements: This set of policies complements the user ID and attributes
database [SP800-63] and defines the minimal requirements for access to the resource.
Requirements may include authenticator assurance levels, such as MFA network location
(e.g., deny access from overseas IP addresses), data sensitivity, and requests for asset
configuration. These requirements should be developed by both the data custodian (i.e.,
those responsible for the data) and those responsible for the business processes that
utilize the data (i.e., those responsible for the mission).

•

Threat intelligence: This is an information feed or feeds about general threats and active
malware operating on the internet. This could also include specific information about
communication seen from the device that may be suspect (such as queries for possible
malware command and control nodes). These feeds can be external services or internal
scans and discoveries and can include attack signatures and mitigations. This is the only
component that will most likely be under the control of a service rather than the
enterprise.

The weight of importance for each data source may be a proprietary algorithm or may be
configured by the enterprise. These weight values can be used to reflect the importance of the
data source to an enterprise.
The final determination is then passed to the PA for execution. The PA’s job is to configure the
necessary PEPs to enable authorized communication. Depending on how the ZTA is deployed,
this may involve sending authentication results and connection configuration information to
gateways and agents or resource portals. PAs may also place a hold or pause on a
communication session to reauthenticate and reauthorize the connection in accordance with
policy requirements. The PA is also responsible for issuing the command to terminate the
connection based on policy (e.g., after a time-out, when the workflow has been completed, due to
a security alert).
3.3.1

Trust Algorithm Variations

There are different ways to implement a TA. Different implementers may wish to weigh the
above factors differently according to the factors’ perceived importance. There are two other
major characteristics that can be used to differentiate TAs. The first is how the factors are
evaluated, whether as binary decisions or weighted parts of a whole “score” or confidence level.
The second is how requests are evaluated in relation to other requests by the same subject,
application/service, or device.
•

Criteria- versus score-based: A criteria-based TA assumes a set of qualified attributes
that must be met before access is granted to a resource or an action (e.g., read/write) is
allowed. These criteria are configured by the enterprise and should be independently
configured for every resource. Access is granted or an action applied to a resource only if
all the criteria are met. A score-based TA computes a confidence level based on values
for every data source and enterprise-configured weights. If the score is greater than the
configured threshold value for the resource, access is granted, or the action is performed.

ZERO TRUST ARCHITECTURE

Otherwise, the request is denied, or access privileges are reduced (e.g., read access is
granted but not write access for a file).
•

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Singular versus contextual: A singular TA treats each request individually and does not
take the subject history into consideration when making its evaluation. This can allow
faster evaluations, but there is a risk that an attack can go undetected if it stays within a
subject’s allowed role. A contextual TA takes the subject or network agent’s recent
history into consideration when evaluating access requests. This means the PE must
maintain some state information on all subjects and applications but may be more likely
to detect an attacker using subverted credentials to access information in a pattern that is
atypical of what the PE sees for the given subject. This also means that the PE must be
informed of user behavior by the PA (and PEPs) that subjects interact with when
communicating. Analysis of subject behavior can be used to provide a model of
acceptable use, and deviations from this behavior could trigger additional authentication
checks or resource request denials.

The two factors are not always dependent on each other. It is possible to have a TA that assigns a
confidence level to every subject and/or device and still considers every access request
independently (i.e., singular). However, contextual, score-based TAs would provide the ability to
offer more dynamic and granular access control, since the score provides a current confidence
level for the requesting account and adapts to changing factors more quickly than static policies
modified by human administrators.
Ideally, a ZTA trust algorithm should be contextual, but this may not always be possible with the
infrastructure components available to the enterprise. A contextual TA can mitigate threats
where an attacker stays close to a “normal” set of access requests for a compromised subject
account or insider attack. It is important to balance security, usability, and cost-effectiveness
when defining and implementing trust algorithms. Continually prompting a subject for
reauthentication against behavior that is consistent with historical trends and norms for their
mission function and role within the organization can lead to usability issues. For example, if an
employee in the HR department of an agency normally accesses 20 to 30 employee records in a
typical workday, a contextual TA may send an alert if the access requests suddenly exceed 100
records in a day. A contextual TA may also send an alert if someone is making access requests
after normal business hours as this could be an attacker exfiltrating records by using a
compromised HR account. These are examples where a contextual TA can detect an attack
whereas a singular TA may fail to detect the new behavior. In another example, an accountant
who typically accesses the financial system during normal business hours is now trying to access
the system in the middle of the night from an unrecognizable location. A contextual TA may
trigger an alert and require the subject to satisfy a more stringent confidence level or other
criteria as outlined in NIST Special Publication 800-63A [SP800-63A].
Developing a set of criteria or weights/threshold values for each resource requires planning and
testing. Enterprise administrators may encounter issues during the initial implementation of ZTA
where access requests that should be approved are denied due to misconfiguration. This will
result in an initial “tuning” phase of deployment. Criteria or scoring weights may need to be
adjusted to ensure that the policies are enforced while still allowing the enterprise’s business
processes to function. How long this tuning phase lasts depends on the enterprise-defined metrics

ZERO TRUST ARCHITECTURE

for progress and tolerance for incorrect access denials/approvals for the resources used in the
workflow.
3.4

Network/Environment Components

In a ZT environment, there should be a separation (logical or possibly physical) of the
communication flows used to control and configure the network and application/service
communication flows used to perform the actual work of the organization. This is often broken
down to a control plane for network control communication and a data plane for
application/service communication flows [Gilman].
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The control plane is used by various infrastructure components (both enterprise-owned and from
service providers) to maintain and configure assets; judge, grant, or deny access to resources; and
perform any necessary operations to set up communication paths between resources. The data
plane is used for actual communication between software components. This communication
channel may not be possible before the path has been established via the control plane. For
example, the control plane could be used by the PA and PEP to set up the communication path
between the subject and the enterprise resource. The application/service workload would then
use the data plane path that was established.
3.4.1

Network Requirements to Support ZTA

1. Enterprise assets have basic network connectivity. The local area network (LAN),
enterprise controlled or not, provides basic routing and infrastructure (e.g., DNS). The
remote enterprise asset may not necessarily use all infrastructure services.
2. The enterprise must be able to distinguish between what assets are owned or
managed by the enterprise and the devices’ current security posture. This is
determined by enterprise-issued credentials and not using information that cannot be
authenticated information (e.g., network MAC addresses that can be spoofed).
3. The enterprise can observe all network traffic. The enterprise records packets seen on
the data plane, even if it is not be able to perform application layer inspection (i.e., OSI
layer 7) on all packets. The enterprise filters out metadata about the connection (e.g.,
destination, time, device identity) to dynamically update policies and inform the PE as it
evaluates access requests.
4. Enterprise resources should not be reachable without accessing a PEP. Enterprise
resources do not accept arbitrary incoming connections from the internet. Resources
accept custom-configured connections only after a client has been authenticated and
authorized. These communication paths are set up by the PEP. Resources may not even
be discoverable without accessing a PEP. This prevents attackers from identifying targets
via scanning and/or launching DoS attacks against resources located behind PEPs. Note
that not all resources should be hidden this way; some network infrastructure components
(e.g., DNS servers) must be accessible.
5. The data plane and control plane are logically separate. The policy engine, policy
administrator, and PEPs communicate on a network that is logically separate and not
directly accessible by enterprise assets and resources. The data plane is used for

ZERO TRUST ARCHITECTURE

application/service data traffic. The policy engine, policy administrator, and PEPs use the
control plane to communicate and manage communication paths between assets. The
PEPs must be able to send and receive messages from both the data and control planes.
6. Enterprise assets can reach the PEP component. Enterprise subjects must be able to
access the PEP component to gain access to resources. This could take the form of a web
portal, network device, or software agent on the enterprise asset that enables the
connection.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

7. The PEP is the only component that accesses the policy administrator as part of a
business flow. Each PEP operating on the enterprise network has a connection to the
policy administrator to establish communication paths from clients to resources. All
enterprise business process traffic passes through one or more PEPs.
8. Remote enterprise assets should be able to access enterprise resources without
needing to traverse enterprise network infrastructure first. For example, a remote
subject should not be required to use a link back to the enterprise network (i.e., virtual
private network [VPN]) to access services utilized by the enterprise and hosted by a
public cloud provider (e.g., email).
9. The infrastructure used to support the ZTA access decision process should be made
scalable to account for changes in process load. The PE(s), PA(s), and PEPs used in a
ZTA become the key components in any business process. Delay or inability to reach a
PEP (or inability of the PEPs to reach the PA/PE) negatively impacts the ability to
perform the workflow. An enterprise implementing a ZTA needs to provision the
components for the expected workload or be able to rapidly scale the infrastructure to
handle increased usage when needed.
10. Enterprise assets may not be able to reach certain PEPs due to policy or observable
factors. For example, there may be a policy stating that mobile assets may not be able to
reach certain resources if the requesting asset is located outside of the enterprise’s home
country. These factors could be based on location (geolocation or network location),
device type, or other criteria.

ZERO TRUST ARCHITECTURE

Deployment Scenarios/Use Cases

Any enterprise environment can be designed with zero trust tenets in mind. Most organizations
already have some elements of zero trust in their enterprise infrastructure or are on their way
through implementation of information security and resiliency policies and best practices.
Several deployment scenarios and use cases lend themselves readily to a zero trust architecture.
For instance, ZTA has its roots in organizations that are geographically distributed and/or have a
highly mobile workforce. That said, any organization can benefit from a zero trust architecture.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

In the use cases below, ZTA is not explicitly indicated since the enterprise likely has both
perimeter-based and possibly ZTA infrastructures. As discussed in Section 7.2, there will likely
be a period when ZTA components and perimeter-based network infrastructure are concurrently
in operation in an enterprise.
4.1

Enterprise with Satellite Facilities

The most common scenario involves an enterprise with a single headquarters and one or more
geographically dispersed locations that are not joined by an enterprise-owned physical network
connection (see Figure 8). Employees at the remote location may not have a full enterpriseowned local network but still need to access enterprise resources to perform their tasks. The
enterprise may have a Multiprotocol Label Switch (MPLS) link to the enterprise HQ network but
may not have adequate bandwidth for all traffic or may not wish for traffic destined for cloudbased applications/services to traverse through the enterprise HQ network. Likewise, employees
may be teleworking or in a remote location and using enterprise-owned or personally-owned
devices. In such cases, an enterprise may wish to grant access to some resources (e.g., employee
calendar, email) but deny access or restrict actions to more sensitive resources (e.g., HR
database).
In this use case, the PE/PA(s) is often hosted as a cloud service (which usually provides superior
availability and would not require remote workers to rely on enterprise infrastructure to access
cloud resources) with end assets having an installed agent (see Section 3.2.1) or accessing a
resource portal (see Section 3.2.3). It may not be most responsive to have the PE/PA(s) hosted on
the enterprise local network as remote offices and workers must send all traffic back to the
enterprise network to reach applications/services hosted by cloud services.

ZERO TRUST ARCHITECTURE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Figure 8: Enterprise with Remote Employees

4.2

Multi-cloud/Cloud-to-Cloud Enterprise

One increasingly common use case for deploying a ZTA is an enterprise utilizing multiple cloud
providers (see Figure 9). In this use case, the enterprise has a local network but uses two or more
cloud service providers to host applications/services and data. Sometimes, the application/service
is hosted on a cloud service that is separate from the data source. For performance and ease of
management, the application hosted in Cloud Provider A should be able to connect directly to the
data source hosted in Cloud Provider B rather than force the application to tunnel back through
the enterprise network.

Figure 9: Multi-cloud Use Case

This use case is the server-server implementation of the CSA’s software defined perimeter (SDP)
specification [CSA-SDP]. As enterprises move to more cloud-hosted applications and services, it
becomes apparent that relying on the enterprise perimeter for security becomes a liability. As
discussed in Section 2.2, ZT principles take the view that there should be no difference between
enterprise-owned and -operated network infrastructure and infrastructure owned and operated by
any other service provider. The zero trust approach to multi-cloud use is to place PEPs at the

ZERO TRUST ARCHITECTURE

access points of each application/service and data source. The PE and PA may be services
located in either cloud or even on a third cloud provider. The client (via a portal or local installed
agent) then accesses the PEPs directly. That way, the enterprise can still manage access to
resources even when hosted outside the enterprise. One challenge is that different cloud
providers have unique ways of implementing similar functionality. Enterprise architects will
need to be aware of the how to implement their enterprise ZTA with each cloud provider they
utilize.
4.3

Enterprise with Contracted Services and/or Nonemployee Access

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Another common scenario is an enterprise that includes on-site visitors and/or contracted service
providers that require limited access to enterprise resources to do their work (see Figure 10). For
example, an enterprise has its own internal applications/services, databases, and assets. These
include services contracted out to providers who may occasionally be on-site to provide
maintenance (e.g., smart heating and lighting systems that are owned and managed by external
providers). These visitors and service providers will need network connectivity to perform their
tasks. A zero trust enterprise could facilitate this by allowing these devices and any visiting
service technician access to the internet while obscuring enterprise resources.

Figure 10: Enterprise with Nonemployee Access

In this example, the organization also has a conference center where visitors interact with
employees. Again, with a ZTA approach of SDPs, employee devices and subjects are
differentiated and may be able to access appropriate enterprise resources. Visitors to the campus
can have internet access but cannot access enterprise resources. They may not even be able to

ZERO TRUST ARCHITECTURE

discover enterprise services via network scans (i.e., prevent active network reconnaissance/eastwest movement).
In this use case, the PE(s) and PA(s) could be hosted as a cloud service or on the LAN (assuming
little or no use of cloud-hosted services). The enterprise assets could have an installed agent (see
Section 3.2.1) or access resources via a portal (see Section 3.2.3). The PA(s) ensures that all
nonenterprise assets (those that do not have installed agents or cannot connect to a portal) cannot
access local resources but may access the internet.
4.4

Collaboration Across Enterprise Boundaries

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

A fourth use case is cross-enterprise collaboration. For example, there is a project involving
employees from Enterprise A and Enterprise B (see Figure 11). The two enterprises may be
separate federal agencies (G2G) or even a federal agency and a private enterprise (G2B).
Enterprise A operates the database used for the project but must allow access to the data for
certain members of Enterprise B. Enterprise A can set up specialized accounts for the employees
of Enterprise B to access the required data and deny access to all other resources, but this can
quickly become difficult to manage. Having both organizations enrolled in a federated ID
management system would allow quicker establishment of these relationships provided that both
organizations’ PEPs can authenticate subjects in a federated ID community.

Figure 11: Cross-Enterprise Collaboration

This scenario can be similar to Use Case 1 (Section 4.1) as employees of both enterprises may
not be located on their organizations’ network infrastructures, and the resource they need to
access may be within one enterprise environment or hosted in the cloud. This means that there do
not need to be complex firewall rules or enterprise-wide access control lists (ACLs) allowing
certain IP addresses belonging to Enterprise B to access resources in Enterprise A based on
Enterprise A’s access policies. How this access is accomplished depends on the technology in
use. Similar to Use Case 1, a PE and PA hosted as a cloud service may provide availability to all
parties without having to establish a VPN or similar. The employees of Enterprise B may be
asked to install a software agent on their asset or access the necessary data resources through a
web gateway (see Section 3.2.3).

4.5

ZERO TRUST ARCHITECTURE

Enterprise with Public- or Customer-Facing Services

A common feature in many enterprises is a public-facing service that may or may not include
user registration (i.e., users must create or have been issued a set of login credentials). Such
services could be for the general public, a set of customers with an existing business relationship,
or a special set of nonenterprise users such as employee dependents. In all cases, it is likely that
requesting assets are not enterprise-owned, and the enterprise is constrained as to what internal
cybersecurity polices can be enforced.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

For a general, public-facing resource that does not require login credentials to access (e.g., public
web page), the tenets of ZTA do not directly apply. The enterprise cannot strictly control the
state of requesting assets, and anonymous public resources (e.g., a public web page) do not
require credentials in order to be accessed.
Enterprises may establish policies for registered public users such as customers (i.e., those with a
business relationship) and special users (e.g., employee dependents). If the users are required to
produce or are issued credentials, the enterprise may institute policies regarding password length,
life cycle, and other details and may provide MFA as an option or requirement. However,
enterprises are limited in the policies they can implement for this class of user. Information about
incoming requests may be useful in determining the state of the public service and detecting
possible attacks masquerading as legitimate users. For example, a registered user portal is known
to be accessed by registered customers using one of a set of common web browsers. A sudden
increase in access requests from unknown browser types or known outdated versions could
indicate an automated attack of some kind, and the enterprise could take steps to limit requests
from these identified clients. The enterprise should also be aware of any statutes or regulations
regarding what information can be collected and recorded about the requesting users and assets.

ZERO TRUST ARCHITECTURE

Threats Associated with Zero Trust Architecture

No enterprise can eliminate cybersecurity risk. When complemented with existing cybersecurity
policies and guidance, identity and access management, continuous monitoring, and general
cyber hygiene, a properly implemented and maintained ZTA can reduce overall risk and protect
against common threats. However, some threats have unique features when implementing a
ZTA.
5.1

Subversion of ZTA Decision Process

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

In ZTA, the policy engine and policy administrator are the key components of the entire
enterprise. No communication between enterprise resources occurs unless it is approved and
possibly configured by the PE and PA. This means that these components must be properly
configured and maintained. Any enterprise administrator with configuration access to the PE’s
rules may be able to perform unapproved changes or make mistakes that can disrupt enterprise
operations. Likewise, a compromised PA could allow access to resources that would otherwise
not be approved (e.g., to a subverted, personally-owned device). Mitigating associated risks
means the PE and PA components must be properly configured and monitored, and any
configuration changes must be logged and subject to audit.
5.2

Denial-of-Service or Network Disruption

In ZTA, the PA is the key component for resource access. Enterprise resources cannot connect to
each other without the PA’s permission and, possibly, configuration action. If an attacker
disrupts or denies access to the PEP(s) or PE/PA (i.e., DoS attack or route hijack), it can
adversely impact enterprise operations. Enterprises can mitigate this threat by having the policy
enforcement reside in a properly secured cloud environment or be replicated in several locations
following guidance on cyber resiliency [SP 800-160v2].
This mitigates the risk but does not eliminate it. Botnets such as Mirai produce massive DoS
attacks against key internet service providers and disrupt service to millions of internet users. 5 It
is also possible that an attacker could intercept and block traffic to a PEP or PA from a portion or
all of the user accounts within an enterprise (e.g., a branch office or even a single remote
employee). In such cases, only a portion of enterprise subjects is affected. This is also possible in
legacy remote-access VPNs and is not unique to ZTA.
A hosting provider may also accidentally take a cloud-based PE or PA offline. Cloud services
have experienced disruptions in the past, both infrastructure as a service (IaaS) 6 and SaaS. 7 An
operational error could prevent an entire enterprise from functioning if the policy engine or
policy administrator component becomes inaccessible from the network.

https://blog.cloudflare.com/inside-mirai-the-infamous-iot-botnet-a-retrospective-analysis/

6 https://aws.amazon.com/message/41926/

7 https://www.nzherald.co.nz/business/news/article.cfm?c_id=3&objectid=12286870

ZERO TRUST ARCHITECTURE

There is also the risk that enterprise resources may not be reachable from the PA, so even if
access is granted to a subject, the PA cannot configure the communication path from the
network. This could happen due to a DDoS attack or simply due to unexpected heavy usage. This
is similar to any other network disruption in that some or all enterprise subjects cannot access a
particular resource due to that resource not being available for some reason.
5.3

Stolen Credentials/Insider Threat

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Properly implemented ZT, information security and resiliency policies, and best practices reduce
the risk of an attacker gaining broad access via stolen credentials or insider attack. The ZT
principle of no implicit trust based on network location means attackers need to compromise an
existing account or device to gain a foothold in an enterprise. A properly developed and
implemented ZTA should prevent a compromised account or asset from accessing resources
outside its normal purview or access patterns. This means that accounts with access policies
around resources that an attacker is interested in would be the primary targets for attackers.
Attackers may use phishing, social engineering, or a combination of attacks to obtain credentials
of valuable accounts. “Valuable” may mean different things based on the attacker’s motivation.
For instance, enterprise administrator accounts may be valuable, but attackers interested in
financial gain may consider accounts that have access to financial or payment resources of equal
value. Implementation of MFA for access requests may reduce the risk of information loss from
a compromised account. However, an attacker with valid credentials (or a malicious insider) may
still be able to access resources for which the account has been granted access. For example, an
attacker or compromised employee who has the credentials and enterprise-owned asset of a valid
human resources employee may still be able to access an employee database.
ZTA reduces risk and prevents any compromised accounts or assets from moving laterally
throughout the network. If the compromised credentials are not authorized to access a particular
resource, they will continue to be denied access to that resource. In addition, a contextual trust
algorithm (see Section 3.3.1) is more likely to detect and respond quickly to this attack than
when occurring in a legacy, perimeter-based network. The contextual TA can detect access
patterns that are out of normal behavior and deny the compromised account or insider threat
access to sensitive resources.
5.4

Visibility on the Network

As mentioned in Section 3.4.1, all traffic is inspected and logged on the network and analyzed to
identify and react to potential attacks against the enterprise. However, as also mentioned, some
(possibly the majority) of the traffic on the enterprise network may be opaque to layer 3 network
analysis tools. This traffic may originate from nonenterprise-owned assets (e.g., contracted
services that use the enterprise infrastructure to access the internet) or applications/services that
are resistant to passive monitoring. The enterprise that cannot perform deep packet inspection or
examine the encrypted traffic and must use other methods to assess a possible attacker on the
network.
That does not mean that the enterprise is unable to analyze encrypted traffic that it sees on the
network. The enterprise can collect metadata (e.g., source and destination addresses, etc.) about

ZERO TRUST ARCHITECTURE

the encrypted traffic and use that to detect an active attacker or possible malware communicating
on the network. Machine learning techniques [Anderson] can be used to analyze traffic that
cannot be decrypted and examined. Employing this type of machine learning would allow the
enterprise to categorize traffic as valid or possibly malicious and subject to remediation.
5.5

Storage of System and Network Information

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

A related threat to enterprise monitoring and analysis of network traffic is the analysis
component itself. If monitor scans, network traffic, and metadata are being stored for building
contextual policies, forensics, or later analysis, that data becomes a target for attackers. Just like
network diagrams, configuration files, and other assorted network architecture documents, these
resources should be protected. If an attacker can successfully gain access to this information,
they may be able to gain insight into the enterprise architecture and identify assets for further
reconnaissance and attack.
Another source of reconnaissance information for an attacker in a ZT enterprise is the
management tool used to encode access policies. Like stored traffic, this component contains
access policies to resources and can give an attacker information on which accounts are most
valuable to compromise (e.g., the ones that have access to the desired data resources).
As for all valuable enterprise data, adequate protections should be in place to prevent
unauthorized access and access attempts. As these resources are vital to security, they should
have the most restrictive access policies and be accessible only from designated or dedicated
administrator accounts.
5.6

Reliance on Proprietary Data Formats or Solutions

ZTA relies on several different data sources to make access decisions, including information
about the requesting subject, asset used, enterprise and external intelligence, and threat analysis.
Often, the assets used to store and process this information do not have a common, open standard
on how to interact and exchange information. This can lead to instances where an enterprise is
locked into a subset of providers due to interoperability issues. If one provider has a security
issue or disruption, an enterprise may not be able to migrate to a new provider without extreme
cost (e.g., replacing several assets) or going through a long transition program (e.g., translating
policy rules from one proprietary format to another). Like DoS attacks, this risk is not unique to
ZTA, but because ZTA is heavily dependent on the dynamic access of information (both
enterprise and service providers), disruption can affect the core business functions of an
enterprise. To mitigate associated risks, enterprises should evaluate service providers on a
holistic basis by considering factors such as vendor security controls, enterprise switching costs,
and supply chain risk management in addition to more typical factors such as performance,
stability, etc.
5.7

Use of Non-person Entities (NPE) in ZTA Administration

Artificial intelligence and other software-based agents are being deployed to manage security
issues on enterprise networks. These components need to interact with the management
components of ZTA (e.g., policy engine, policy administrator), sometimes in lieu of a human
administrator. How these components authenticate themselves in an enterprise implementing a

ZERO TRUST ARCHITECTURE

ZTA is an open issue. It is assumed that most automated technology systems will use some
means to authenticate when using an API to resource components.
The biggest risk when using automated technology for configuration and policy enforcement is
the possibility of false positives (innocuous actions mistaken for attacks) and false negatives
(attacks mistaken for normal activity) impacting the security posture of the enterprise. This can
be reduced with regular retuning analysis to correct mistaken decisions and improve the decision
process.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The associated risk is that an attacker will be able to induce or coerce an NPE to perform some
task that the attacker is not privileged to perform. The software agent may have a lower bar for
authentication (e.g., API key versus MFA) to perform administrative or security-related tasks
compared with a human user. If an attacker can interact with the agent, they could theoretically
trick the agent into allowing the attacker greater access or into performing some task on behalf of
the attacker. There is also a risk that an attacker could gain access to a software agent’s
credentials and impersonate the agent when performing tasks.

ZERO TRUST ARCHITECTURE

Zero Trust Architecture and Possible Interactions with Existing Federal
Guidance

Several existing federal policies and guidance intersect with the planning, deployment, and
operation of a ZTA. These policies do not prohibit an enterprise from moving to a more zero
trust-oriented architecture but can influence development of a zero trust strategy for an agency.
When complemented with existing cybersecurity policies and guidance, ICAM, continuous
monitoring, and general cyber hygiene, ZTA may reinforce an organization’s security posture
and protect against common threats.
6.1

ZTA and NIST Risk Management Framework

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

A ZTA deployment involves developing access polices around acceptable risk to the designated
mission or business process (see Section 7.3.3). It is possible to deny all network access to a
resource and allow access only via a connected terminal, but this is disproportionately restrictive
in the majority of cases and could inhibit work from being accomplished. For a federal agency to
perform its mission, there is an acceptable level of risk. The risks associated with performing the
given mission must be identified and evaluated, and either accepted or mitigated. To assist in
this, the NIST Risk Management Framework (RMF) was developed [SP800-37].
ZTA planning and implementation may change the authorization boundaries defined by the
enterprise. This is due to the addition of new components (e.g., policy engine, policy
administrator, and PEPs) and a reduction of reliance on network perimeter defenses. The overall
process described in the RMF will not change in a ZTA.
6.2

Zero Trust and NIST Privacy Framework

Protecting the privacy of users and private information (e.g., personally identifiable information)
is a prime concern for organizations. Privacy and data protections are included in compliance
programs such as FISMA and the Heath Insurance Portability and Accountability Act (HIPAA).
In response, NIST produced a Privacy Framework for use by organizations [NISTPRIV]. This
document provides a framework to describe privacy risks and mitigation strategies, as well as a
process for an enterprise to identify, measure, and mitigate risks to user privacy and private
information stored and processed by an organization. This includes personal information used by
the enterprise to support ZTA operations and any biometric attributes used in access request
evaluations.
Part of the core requirements for ZT is that an enterprise should inspect and log traffic (or at least
log and inspect metadata when dealing with traffic that cannot be decrypted by monitoring
systems) in its environment. Some of this traffic may contain private information or have
associated privacy risks. Organizations will need to identify any possible risks associated with
intercepting, scanning, and logging network traffic [NISTIR 8062]. This may include actions
such as informing users, obtaining consent (via a login page, banner, or similar), and educating
enterprise users. The NIST Privacy Framework [NISTPRIV] could help in developing a formal
process to identify and mitigate any privacy-related risks to an enterprise developing a zero trust
architecture.

6.3

ZERO TRUST ARCHITECTURE

ZTA and Federal Identity, Credential, and Access Management Architecture

Subject provisioning is a key component of ZTA. The policy engine cannot determine if
attempted connections are authorized to connect to a resource if the PE has insufficient
information to identify associated subjects and resources. Strong subject provision and
authentication policies need to be in place before moving to a more zero trust–aligned
deployment. Enterprises need a clear set of subject attributes and policies that can be used by a
PE to evaluate access requests.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The Office of Management and Budget (OMB) issued M-19-17 on improving identity
management for the Federal Government. The goal of the policy is to develop “…a common
vision for identity as an enabler of mission delivery, trust, and safety of the Nation” [M-19-17].
The memo calls on all federal agencies to form an ICAM office to govern efforts related to
identity issuance and management. Many of these management policies should use the
recommendations in NIST SP 800-63-3, Digital Identity Guidelines [SP800-63]. As ZTA is
heavily dependent on precise identity management, any ZTA effort will need to integrate the
agency’s ICAM policy.
6.4

ZTA and Trusted Internet Connections 3.0

TIC is a federal cybersecurity initiative jointly managed by OMB, DHS, and the General
Services Administration (GSA), and is intended to establish a network security baseline across
the Federal Government. Historically, TIC was a perimeter-based cybersecurity strategy which
required agencies to consolidate and monitor their external network connections. Inherent in TIC
1.0 and TIC 2.0 is the assumption that the inside of the perimeter is “trusted,” whereas ZTA
assumes that network location does not infer “trust” (i.e., there is no “trust” on an agency’s
internal network). TIC 2.0 provides a list of network-based security capabilities (e.g. content
filtering, monitoring, authentication, and others) to be deployed at the TIC Access Point at the
agency’s perimeter; many of these capabilities are aligned with ZT principles.
TIC 3.0 has been updated to accommodate cloud services and mobile devices [M-19-26]. In TIC
3.0, it is recognized that the definition of “trust” may vary across specific computing contexts
and that agencies have different risk tolerances for defining trust zones. In addition, TIC 3.0 has
an updated TIC Security Capability Handbook, which defines two types of security capabilities:
(1) Universal Security Capabilities that apply at the enterprise level, and (2) PEP Security
Capabilities that are network-level capabilities to be applied to multiple policy enforcement
points (PEPs), as defined in TIC use cases. The PEP Security Capabilities may be applied at any
appropriate PEP located along a given data flow instead of at a single PEP at the agency
perimeter. Many of these TIC 3.0 security capabilities directly support ZTA (e.g., encrypted
traffic, strong authentication, microsegmentation, network and system inventory, and others).
TIC 3.0 defines specific use cases that describe the implementation of trust zones and security
capabilities across specific applications, services, and environments.
TIC 3.0 is focused on network-based security protections, whereas ZTA is a more inclusive
architecture addressing application, user, and data protections. As TIC 3.0 evolves its use
cases, it is likely that a ZTA TIC use case will be developed to define the network protections to
be deployed at ZTA enforcement points.

6.5

ZERO TRUST ARCHITECTURE

ZTA and EINSTEIN (NCPS – National Cybersecurity Protection System)

NCPS (operationally known as EINSTEIN) is an integrated system-of-systems that delivers
intrusion detection, advanced analytics, information sharing, and intrusion prevention
capabilities to defend the Federal Government from cyber threats. The goals of NCPS, which
align with the overarching goals of zero trust, are to manage cyber risk, improve cyber
protection, and empower partners to secure cyber space. EINSTEIN sensors enable CISA’s
National Cybersecurity and Communications Integration Center (NCCIC) to defend federal
networks and respond to significant incidents at federal agencies.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The placement of NCPS sensors for DHS situational awareness is based on a perimeter network
defense in the Federal Government, while ZTA moves protections closer to the assets, data and
all other resources. The NCPS program is evolving to ensure that situational awareness is
preserved through utilization of security information about cloud-based traffic, helping to set the
foundation for expanded situational awareness telemetry from ZTA systems. NCPS intrusion
prevention functions would also require evolution to be able to inform policy enforcement at
both the current NCPS locations as well as ZTA systems. As ZTA is adopted across the Federal
Government, the NCPS implementation would need to continually evolve, or new capabilities
would need to be deployed to fulfill NCPS objectives. Incident responders could potentially
leverage information from the authentication, traffic inspection, and logging of agency traffic
available to federal agencies that have implemented a zero trust architecture. Information
generated in a ZTA may better inform event impact quantification; machine learning tools could
use ZTA data to improve detection; and additional logs from ZTA may be saved for after-thefact analyses by incident responders.
6.6

ZTA and DHS Continuous Diagnostics and Mitigations (CDM) Program

The DHS CDM program is an effort to improve federal agency information technology (IT).
Vital to that posture is an agency’s insight into the assets, configuration, and subjects within
itself. To protect a system, agencies need to set up processes to discover and understand the basic
components and actors in their infrastructure:
•
•
•
•

What is connected? What devices, applications, and services are used by the
organization? This includes observing and improving the security posture of these
artifacts as vulnerabilities and threats are discovered.
Who is using the network? What users are part of the organization or are external and
allowed to access enterprise resources? These include NPEs that may be performing
autonomous actions.
What is happening on the network? An enterprise needs insight into traffic patterns
and messages between systems.
How is data protected? The enterprise needs a set policy on how information is
protected at rest, in transit, and in use.

Having a strong CDM program implementation is key to the success of ZTA. For example, to
move to ZTA, an enterprise must have a system to discover and record physical and virtual
assets to create a usable inventory. The DHS CDM program has initiated several efforts to build
the capabilities needed within federal agencies to move to a ZTA. For example, the DHS

ZERO TRUST ARCHITECTURE

Hardware Asset Management (HWAM) [HWAM] program is an effort to help agencies identify
devices on their network infrastructure to deploy a secure configuration. This is similar to the
first steps in developing a road map to ZTA. Agencies must have visibility into the assets active
on the network (or those accessing resources remotely) to categorize, configure, and monitor the
network’s activity.
6.7

ZTA, Cloud Smart, and the Federal Data Strategy

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The Cloud Smart 8 strategy, updated Data Center Optimization Initiative [M-19-19] policy, and
Federal Data Strategy 9 all influence some requirements for agencies planning a ZTA. These
policies require agencies to inventory and assess how they collect, store, and access data, both on
premises and in the cloud.
This inventory is critical to determining what business processes and resources would benefit
from implementing a ZTA. Data resources and applications and services that are primarily cloudbased or primarily used by remote workers are good candidates for a ZTA approach (see Section
7.3.3) because the subjects and resources are located outside of the enterprise network perimeter
and are likely to see the most benefit in use, scalability, and security.
One additional consideration with the Federal Data Strategy is how to make agency data assets
accessible to other agencies or the public. This corresponds with the cross-enterprise
collaboration ZTA use case (see Section 4.4). Agencies using a ZTA for these assets may need to
take collaboration or publication requirements into account when developing the strategy.

8 Federal Cloud Computing Strategy: https://cloud.cio.gov/strategy/
9 Federal Data Strategy: https://strategy.data.gov/

ZERO TRUST ARCHITECTURE

Migrating to a Zero Trust Architecture

Implementing a ZTA is a journey rather than a wholesale replacement of infrastructure or
processes. An organization should seek to incrementally implement zero trust principles, process
changes, and technology solutions that protect its highest value data assets. Most enterprises will
continue to operate in a hybrid zero-trust/perimeter-based mode for an indefinite period while
continuing to invest in ongoing IT modernization initiatives. Having an IT modernization plan
that includes moving to an architecture based on ZT principles may help an enterprise form
roadmaps for small scale workflow migrations.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

How an enterprise migrates to a strategy depends on its current cybersecurity posture and
operations. An enterprise should reach a baseline of competence before it becomes possible to
deploy a significant ZT-focused environment [ACT-IAC]. This baseline includes having assets,
subjects, business processes, traffic flows and dependency mappings identified and cataloged for
the enterprise. The enterprise needs this information before it can develop a list of candidate
business processes and the subjects/assets involved in this process.
7.1

Pure Zero Trust Architecture

In a greenfield approach, it would be possible to build a zero trust architecture from the ground
up. Assuming the enterprise knows the applications/services and workflows that it wants to use
for its operations, it can produce an architecture based on zero trust tenets for those workflows.
Once the workflows are identified, the enterprise can narrow down the components needed and
begin to map how the individual components interact. From that point, it is an engineering and
organizational exercise in building the infrastructure and configuring the components. This may
include additional organizational changes depending on how the enterprise is currently set up
and operating.
In practice, this is rarely a viable option for federal agencies or any organization with an existing
network. However, there may be times when an organization is asked to fulfill a new
responsibility that would require building its own infrastructure. In these cases, it might be
possible to introduce ZT concepts to some degree. For example, an agency may be given a new
responsibility that entails building a new application, service, or database. The agency could
design the newly needed infrastructure around ZT principles and secure system engineering
[SP8900-160v1], such as evaluating subjects’ trust before granting access and establishing
micro-perimeters around new resources. The degree of success depends on how dependent this
new infrastructure is on existing resources (e.g., ID management systems).
7.2

Hybrid ZTA and Perimeter-Based Architecture

It is unlikely that any significant enterprise can migrate to zero trust in a single technology
refresh cycle. There may be an indefinite period when ZTA workflows coexist with non-ZTA
workflows in an enterprise. Migration to a ZTA approach to the enterprise may take place one
business process at a time. The enterprise needs to make sure that the common elements (e.g., ID
management, device management, event logging) are flexible enough to operate in a ZTA and
perimeter-based hybrid security architecture. Enterprise architects may also want to restrict ZTA
candidate solutions to those that can interface with existing components.

ZERO TRUST ARCHITECTURE

Migrating an existing workflow to a ZTA will likely require (at least) a partial redesign.
Enterprises may take this opportunity to adopt secure system engineering [SP800-160v1]
practices if they have not already done so for workflows.
7.3

Steps to Introducing ZTA to a Perimeter-Based Architected Network

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Migrating to ZTA requires an organization to have detailed knowledge of its assets (physical and
virtual), subjects (including user privileges), and business processes. This knowledge is accessed
by the PE when evaluating resource requests. Incomplete knowledge will most often lead to a
business process failure where the PE denies requests due to insufficient information. This is
especially an issue if there are unknown “shadow IT” deployments operating within an
organization.
Before undertaking an effort to bring ZTA to an enterprise, there should be a survey of assets,
subjects, data flows, and workflows. This awareness forms the foundational state that must be
reached before a ZTA deployment is possible. An enterprise cannot determine what new
processes or systems need to be in place if there is no knowledge of the current state of
operations. These surveys can be conducted in parallel, but both are tied to examination of the
business processes of the organization. These steps can be mapped to the steps in the RMF
[SP800-37] as any adoption of a ZTA is a process to reduce risk to an agency’s business
functions. The pathway to implementing a ZTA can be visualized in Figure 12.

Figure 12: ZTA Deployment Cycle

ZERO TRUST ARCHITECTURE

After the initial inventory is created, there is a regular cycle of maintenance and updating. This
updating may either change business processes or not have any impact, but an evaluation of
business processes should be conducted. For example, a change in digital certificate providers
may not appear to have a significant impact but may involve certificate root store management,
Certificate Transparency log monitoring, and other factors that are not apparent at first.
7.3.1

Identify Actors on the Enterprise

For a zero trust enterprise to operate, the PE must have knowledge of enterprise subjects.
Subjects could encompass both human and possible NPEs, such as service accounts that interact
with resources.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Users with special privileges, such as developers or system administrators, require additional
scrutiny when being assigned attributes or roles. In many legacy security architectures, these
accounts may have blanket permission to access all enterprise resources. ZTA should allow
developers and administrators to have sufficient flexibility to satisfy their business requirements
while using logs and audit actions to identify access behavior patterns. ZTA deployments may
require administrators to satisfy a more stringent confidence level or criteria as outlined in NIST
SP 800-63A, Section 5 [SP800-63A].
7.3.2

Identify Assets Owned by the Enterprise

As mentioned in Section 2.1, one of the key requirements of ZTA is the ability to identify and
manage devices. ZTA also requires the ability to identify and monitor nonenterprise-owned
devices that may be on enterprise-owned network infrastructure or that access enterprise
resources. The ability to manage enterprise assets is key to the successful deployment of ZTA.
This includes hardware components (e.g., laptops, phones, IoT devices) and digital artifacts (e.g.,
user accounts, applications, digital certificates). It may not be possible to conduct a complete
census on all enterprise-owned assets, so an enterprise should consider building the capability to
quickly identify, categorize, and assess newly discovered assets that are on enterprise-owned
infrastructure.
This goes beyond simply cataloging and maintaining a database of enterprise assets. This also
includes configuration management and monitoring. The ability to observe the current state of an
asset is part of the process of evaluating access requests (see Section 2.1). This means that the
enterprise must be able to configure, survey, and update enterprise assets, such as virtual assets
and containers. This also includes both its physical (as best estimated) and network location. This
information should inform the PE when making resource access decisions.
Nonenterprise-owned assets and enterprise-owned “shadow IT” should also be cataloged as well
as possible. This may include whatever is visible by the enterprise (e.g., MAC address, network
location) and augmented by administrator data entry. This information is not only used for access
decisions (as collaborator and BYOD assets may need to contact PEPs) but also for monitoring
and forensics logging by the enterprise. Shadow IT presents a special problem in that these
resources are enterprise-owned but not managed like other resources. Certain ZTA approaches
(mainly network-based) may even cause shadow IT components to become unusable as they may
not be known and included in network access policies.

ZERO TRUST ARCHITECTURE

Many federal agencies have already begun identifying enterprise assets. Agencies that have
established CDM program capabilities, such as HWAM [HWAM] and Software Asset
Management (SWAM) [SWAM], have a rich set of data to draw from when enacting a ZTA.
Agencies may also have a list of ZTA candidate processes that involve High Value Assets
(HVA) [M-19-03] that have been identified as key to the agency mission. This work would need
to exist enterprise- or agency-wide before any business process could be (re)designed with a
ZTA. These programs must be designed to be expandable and adaptable to changes in the
enterprise, not only when migrating to ZTA but also when accounting for new assets, services,
and business processes that become part of the enterprise.
7.3.3

Identify Key Processes and Evaluate Risks Associated with Executing Process

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The third inventory that an agency should undertake is to identify and rank the business
processes, data flows, and their relation in the missions of the agency. Business processes should
inform the circumstances under which resource access requests are granted and denied. An
enterprise may wish to start with a low-risk business process for the first transition to ZTA as
disruptions will likely not negatively impact the entire organization. Once enough experience is
gained, more critical business processes can become candidates.
Business processes that utilize cloud-based resources or are used by remote workers are often
good candidates for ZTA and would likely see improvements to availability and security. Rather
than project the enterprise perimeter into the cloud or bring clients into the enterprise network
via a VPN, enterprise clients can request cloud services directly. The enterprise’s PEPs ensure
that enterprise policies are followed before resource access is granted to a client. Planners should
also consider potential tradeoffs in performance, user experience, and possible increased
workflow fragility that may occur when implementing ZTA for a given business process.
7.3.4

Formulating Policies for the ZTA Candidate

The process of identifying a candidate service or business workflow depends on several factors:
the importance of the process to the organization, the group of subjects affected, and the current
state of resources used for the workflow. The value of the asset or workflow based on risk to the
asset or workflow can be evaluated using the NIST Risk Management Framework [SP800-37].
After the asset or workflow is identified, identify all upstream resources (e.g., ID management
systems, databases, micro-services), downstream resources (e.g., logging, security monitoring),
and entities (e.g., subjects, service accounts) that are used or affected by the workflow. This may
influence the candidate choice as a first migration to ZTA. An application/service used by an
identified subset of enterprise subjects (e.g., a purchasing system) may be preferred over one that
is vital to the entire subject base of the enterprise (e.g., email).
The enterprise administrators then need to determine the set of criteria (if using a criteria-based
TA) or confidence level weights (if using a score-based TA) for the resources used in the
candidate business process (see Section 3.3.1). Administrators may need to adjust these criteria
or values during the tuning phase. These adjustments are necessary to ensure that policies are
effective but do not hinder access to resources.

7.3.5

ZERO TRUST ARCHITECTURE

Identifying Candidate Solutions

Once a list of candidate business processes has been developed, enterprise architects can
compose a list of candidate solutions. Some deployment models (see Section 3.1) are better
suited to particular workflows and current enterprise ecosystems. Likewise, some vendor
solutions are better suited to some use cases than others. These are some factors to consider:

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

•

Does the solution require that components be installed on the client asset? This may
limit business processes where nonenterprise-owned assets are used or desired, such as
BYOD or cross-agency collaborations.

•

Does the solution work where the business process resources exist entirely on
enterprise premises? Some solutions assume that requested resources will reside in the
cloud (so-called north-south traffic) and not within an enterprise perimeter (east-west
traffic). The location of candidate business process resources will influence candidate
solutions as well as the ZTA for the process.

•

Does the solution provide a means to log interactions for analysis? A key component
of ZT is the collection and use of data related to the process flow that feeds back into the
PE when making access decisions.

•

Does the solution provide broad support for different applications, services, and
protocols? Some solutions may support a broad range of protocols (web, secure shell
[SSH], etc.) and transports (IPv4 and IPv6), while others may only work with a narrow
focus such as web or email.

•

Does the solution require changes to subject behavior? Some solutions may require
additional steps to perform a given workflow. This may change how enterprise subjects
perform the workflow.

One solution is to model an existing business process as a pilot program rather than just a
replacement. This pilot program could be made general to apply to several business processes or
be made specific to one use case. The pilot can be used as a “proving ground” for ZTA before
transitioning subjects to the ZTA deployment and away from the legacy process infrastructure.
7.3.6

Initial Deployment and Monitoring

Once the candidate workflow and ZTA components are chosen, the initial deployment can start.
Enterprise administrators must implement the developed policies by using the selected
components but may wish to operate in an observation and monitoring mode at first. Few
enterprise policy sets are complete in their first iterations: important user accounts (e.g.,
administrator accounts) may be denied access to resources they need or may not need all the
access privileges they have been assigned.
The new ZT business workflow could be operated in reporting-only mode for some time to make
sure the policies are effective and workable. This also allows the enterprise to gain an
understanding of baseline asset and resource access requests, behavior, and communication
patterns. Reporting-only means that access should be granted for most requests, and logs and
traces of connections should be compared with the initial developed policy. Basic policies such

ZERO TRUST ARCHITECTURE

as denying requests that fail MFA or appear from known, attacker controlled or subverted IP
addresses should be enforced and logged, but after initial deployment, access polices should be
more lenient to collect data from actual interactions of the ZT workflow. Once the baseline
activity patterns for the workflow has been established, anomalous behavior can be more easily
identify. If it is not possible to operate in a more lenient nature, enterprise network operators
should monitor logs closely and be prepared to modify access policies based on operational
experience.
7.3.7

Expanding the ZTA

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

When enough confidence is gained and the workflow policy set is refined, the enterprise enters
the steady operational phase. The network and assets are still monitored, and traffic is logged
(see Section 2.1), but responses and policy modifications are done at a lower tempo as they
should not be severe. The subjects and stakeholders of the resources and processes involved
should also provide feedback to improve operations. At this stage, the enterprise administrators
can begin planning the next phase of ZT deployment. Like the previous rollout, a candidate
workflow and solution set need to be identified and initial policies developed.
However, if a change occurs to the workflow, the operating ZT architecture needs to be
reevaluated. Significate changes to the system—such as new devices, major updates to software
(especially ZT logical components), and shifts in organizational structure—may result in changes
to the workflow or policies. In effect, the entire process should be reconsidered with the
assumption that some of the work has already been done. For example, new devices have been
purchased, but no new user accounts have been created, so only the device inventory needs to be
updated.

ZERO TRUST ARCHITECTURE

References

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

[ACT-IAC]

American Council for Technology and Industry Advisory Council (2019)
Zero Trust Cybersecurity Current Trends. Available at
https://www.actiac.org/zero-trust-cybersecurity-current-trends

[Anderson]

Anderson B, McGrew D (2017) Machine Learning for Encrypted
Malware Traffic Classification: Accounting for Noisy Labels and NonStationarity. Proceedings of the 23rd ACM SIGKDD International
Conference on Knowledge Discovery and Data Mining (ACM, Halifax,
Nova Scotia, Canada), pp 1723-1732.
https://doi.org/10.1145/3097983.3098163

[BCORE]

Department of Defense CIO (2007). Department of Defense Global
Information Grid Architecture Vision Version 1.0 June 2007. Available at
http://www.acqnotes.com/Attachments/DoD%20GIG%20Architectural%
20Vision,%20June%2007.pdf

[CSA-SDP]

Cloud Security Alliance (2015) SDP Specification 1.0. Available at
https://cloudsecurityalliance.org/artifacts/sdp-specification-v1-0/

[FIPS199]

National Institute of Standards and Technology (2004) Standards for
Security Categorization of Federal Information and Information Systems.
(U.S. Department of Commerce, Washington, DC), Federal Information
Processing Standards Publication (FIPS) 199.
https://doi.org/10.6028/NIST.FIPS.199

[Gilman]

Gilman E, Barth D (2017) Zero Trust Networks: Building Secure Systems
in Untrusted Networks (O’Reilly Media, Inc., Sebastopol, CA), 1st Ed.

[HWAM]

Department of Homeland Security (2015) Hardware Asset Management
(HWAM) Capability Description. Available at https://www.uscert.gov/sites/default/files/cdm_files/HWAM_CapabilityDescription.pdf

[IBNVN]

Cohen R, Barabash K, Rochwerger B, Schour L, Crisan D, Birke R,
Minkenberg C, Gusat M, Recio R, Jain V (2013) An Intent-based
Approach for Network Virtualization. 2013 IFIP/IEEE International
Symposium on Integrated Network Management (IM 2013). (IEEE,
Ghent, Belgium), pp 42-50. Available at
https://ieeexplore.ieee.org/document/6572968

[JERICHO]

The Jericho Forum (2007) Jericho Forum Commandments, version 1.2.
Available at
https://collaboration.opengroup.org/jericho/commandments_v1.2.pdf

[M-19-03]

Office of Management and Budget (2018) Strengthening the
Cybersecurity of Federal Agencies by Enhancing the High Value Asset

ZERO TRUST ARCHITECTURE

Program. (The White House, Washington, DC), OMB Memorandum M19-03, December 10, 2018. Available at https://www.whitehouse.gov/wpcontent/uploads/2018/12/M-19-03.pdf

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

[M-19-17]

Office of Management and Budget (2019) Enabling Mission Delivery
through Improved Identity, Credential, and Access Management. (The
White House, Washington, DC), OMB Memorandum M-19-17, May 21,
2019. Available at https://www.whitehouse.gov/wpcontent/uploads/2019/05/M-19-17.pdf

[M-19-19]

Office of Management and Budget (2019) Update on Data Center
Optimization Initiative (DCOI). (The White House, Washington, DC),
OMB Memorandum M-19-19, June 25, 2019. Available at
https://datacenters.cio.gov/assets/files/m_19_19.pdf

[M-19-26]

Office of Management and Budget (2019) Update to the Trusted Internet
Connections (TIC) Initiative. (The White House, Washington, DC), OMB
Memorandum M-19-26, September 12, 2019. Available at
https://www.whitehouse.gov/wp-content/uploads/2019/09/M-19-26.pdf

[NISTIR 7987]

Ferraiolo DF, Gavrila S, Jansen W (2015) Policy Machine: Features,
Architecture, and Specification. (National Institute of Standards and
Technology, Gaithersburg, MD), NIST Interagency or Internal Report
(IR) 7987, Rev. 1. https://doi.org/10.6028/NIST.IR.7987r1

[NISTIR 8062]

Brooks SW, Garcia ME, Lefkovitz NB, Lightman S, Nadeau EM (2017)
An Introduction to Privacy Engineering and Risk Management in Federal
Systems. (National Institute of Standards and Technology, Gaithersburg,
MD), NIST Interagency or Internal Report (IR) 8062.
https://doi.org/10.6028/NIST.IR.8062

[NISTPRIV]

National Institute of Standards and Technology (2020) Privacy
Framework: A Tool for Improving Privacy Through Enterprise Risk
Management, Version 1.0. (National Institute of Standards and
Technology, Gaithersburg, MD).
https://doi.org/10.6028/NIST.CSWP.01162020

[SDNBOOK]

Nadeau T, Gray K (2013) SDN: Software Defined Networks: An
Authoritative Review of Network Programmability Technologies.
(O’Reilly) 1st Ed.

[SP800-37]

Joint Task Force (2018) Risk Management Framework for Information
Systems and Organizations: A System Life Cycle Approach for Security
and Privacy. (National Institute of Standards and Technology,
Gaithersburg, MD), NIST Special Publication (SP) 800-37, Rev. 2.
https://doi.org/10.6028/NIST.SP.800-37r2

ZERO TRUST ARCHITECTURE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

[SP800-63]

Grassi PA, Garcia ME, Fenton JL (2017) Digital Identity Guidelines.
(National Institute of Standards and Technology, Gaithersburg, MD),
NIST Special Publication (SP) 800-63-3, Includes updates as of March 2,
2020. https://doi.org/10.6028/NIST.SP.800-63-3

[SP800-63A]

Grassi PA, Fenton JL, Lefkovitz NB, Danker JM, Choong Y-Y, Greene
KK, Theofanos MF (2017) Digital Identity Guidelines: Enrollment and
Identity Proofing. (National Institute of Standards and Technology,
Gaithersburg, MD), NIST Special Publication (SP) 800-63A, Includes
updates as of March 2, 2020. https://doi.org/10.6028/NIST.SP.800-63A

[SP800-160v1]

Ross R, McEvilley M, Oren JC (2016) Systems Security Engineering:
Considerations for a Multidisciplinary Approach in the Engineering of
Trustworthy Secure Systems. (National Institute of Standards and
Technology, Gaithersburg, MD), NIST Special Publication (SP) 800-160,
Vol. 1, Includes updates as of March 21, 2018.
https://doi.org/10.6028/NIST.SP.800-160v1

[SP800-160v2]

Ross R, Pillitteri V, Graubart R, Bodeau D, McQuaid R (2019)
Developing Cyber Resilient Systems: A Systems Security Engineering
Approach. (National Institute of Standards and Technology, Gaithersburg,
MD), NIST Special Publication (SP) 800-160, Vol. 2.
https://doi.org/10.6028/NIST.SP.800-160v2

[SP800-162]

Hu VC, Ferraiolo DF, Kuhn R, Schnitzer A, Sandlin K, Miller R,
Scarfone KA (2014) Guide to Attribute Based Access Control (ABAC)
Definition and Considerations. (National Institute of Standards and
Technology, Gaithersburg, MD), NIST Special Publication (SP) 800-162,
Includes updates as of August 2, 2019.
https://doi.org/10.6028/NIST.SP.800-162

[SWAM]

Department of Homeland Security (2015) Software Asset Management
(SWAM) Capability Description. Available at https://www.uscert.gov/sites/default/files/cdm_files/SWAM_CapabilityDescription.pdf

ZERO TRUST ARCHITECTURE

Appendix A—Acronyms

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

API

Application Programming Interface

BYOD

Bring Your Own Device

CDM

Continuous Diagnostics and Mitigation

DHS

Department of Homeland Security

DoS

Denial of Service

G2B

Government to Business (private industry)

G2G

Government to Government

NIST

National Institute of Standards and Technology

NPE

Non-Person Entity

PA

Policy Administrator

PDP

Policy Decision Point

PE

Policy Engine

PEP

Policy Enforcement Point

PKI

Public Key Infrastructure

RMF

NIST Risk Management Framework

SDN

Software Defined Network

SDP

Software Defined Perimeter

SIEM

Security Information and Event Monitoring

TIC

Trusted Internet Connections

VPN

Virtual Private Network

ZT

Zero Trust

ZTA

Zero Trust Architecture

ZERO TRUST ARCHITECTURE

Appendix B—Identified Gaps in the Current State-of-the-Art in ZTA

The current maturity of zero trust components and solutions was surveyed during the research
conducted in the development of this document. This survey concluded that the current state of
the ZTA ecosystem is not mature enough for widespread adoption. While it is possible to use
ZTA strategies to plan and deploy an enterprise environment, there is no single solution that
provides all the necessary components. Also, few ZTA components available today can be used
for all of the various workflows present in an enterprise.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The following is a summary of identified gaps in the ZTA ecosystem and areas that need further
investigation. Some of these areas have some foundation of work, but how ZTA tenets change
these areas is not well-known as there is not enough experience with diverse ZTA-focused
enterprise environments.
B.1

Technology Survey

Multiple vendors were invited to present their products and views on zero trust. The goal of this
survey was to identify missing pieces that prevent agencies from moving to a zero trust based
enterprise infrastructure now or maintaining an existing ZTA implementation. These gaps can be
categorized into immediate deployment (immediate or short term), systemic gaps that affect
maintenance or operations (short or midterm), and missing knowledge (areas for future research).
They are summarized in Table B-1.
Table B-1: Summary of Identified Deployment Gaps

Category
Immediate
deployment

Systemic

Areas needing
more research

Example Questions
•

How should procurement
requirements be written?

•

How does a ZTA plan work with
TIC, FISMA, and other
requirements?

•

How can vendor lock-in be
prevented?

•

How do different ZTA environments
interact?

•

How will threats evolve in the face of
ZTA?

•

How will business processes change
in the face of ZTA?

Identified Gaps
•

Lack of a common
framework and vocabulary
for ZTA

•

Perception that ZTA
conflicts with existing
policy

•

Too much reliance on
vendor APIs

•

What a successful
compromise looks like in
an enterprise with a ZTA

•

Documented end user
experience in an enterprise
with a ZTA

B.2

ZERO TRUST ARCHITECTURE

Gaps that Prevent an Immediate Move to ZTA

These are the issues that are slowing adoption of a ZTA at present. These were classified as
immediate issues, and no thought of future maintenance or migration was considered for this
category. A forward-thinking enterprise may also consider the maintenance category to be of
immediate concern in preventing the initial deployment of ZTA components, but these issues are
considered a separate category for this analysis.
B.2.1

Lack of Common Terms for ZTA Design, Planning, and Procurement

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

Zero trust as a strategy for the design and deployment of enterprise infrastructure is still a
forming concept. Industry has not yet coalesced around a single set of terms or concepts to
describe ZTA components and operations. This makes it difficult for organizations (e.g., federal
agencies) to develop coherent requirements and policies for designing zero trust enterprise
infrastructure and procuring components.
The driver for Sections 2.1 and 3.1 is an initial attempt to form a neutral base of terms and
concepts to describe ZTA. The abstract ZTA components and deployment models were
developed to serve as basic terms and ways to think about ZTA. The goal is to provide a
common way to view, model, and discuss ZTA solutions when developing enterprise
requirements and performing market surveys. The above sections may prove to be incomplete as
more experience is gained with ZTA in federal agencies, but they currently serve as a base for a
common conceptual framework.
B.2.2

Perception that ZTA Conflicts with Existing Federal Cybersecurity Policies

There is a misconception that ZTA is a single framework with a set of solutions that are
incompatible with the existing view of cybersecurity. Zero trust should instead be viewed as an
evolution of current cybersecurity strategies as many of the concepts and ideas have been
circulating for a long time. Federal agencies have been encouraged to take a more zero trust
approach to cybersecurity through existing guidance (see Section 6). If an agency has a mature
ID management system and robust CDM capabilities in place, it is on the road to a ZTA (see
Section 7.3). This gap is based on a misconception of ZTA and how it has evolved from previous
cybersecurity paradigms.
B.3

Systemic Gaps that Impact ZTA

These are the gaps that affect initial implementation and deployment of ZTA and continued
operation/maturity. These gaps could slow the adoption of ZTA in agencies or result in
fragmentation of the ZTA component industry. Systemic gaps are areas where open standards
(produced either by a standards development organization [SDO] or industry consortium) can
help.
B.3.3

Standardization of Interfaces Between Components

During the technology survey, it became apparent that no one vendor offers a single solution that
will provide zero trust. Furthermore, it might not be desirable to use a single-vendor solution to

ZERO TRUST ARCHITECTURE

achieve zero trust and thereby risk vendor lock-in. This leads to interoperability within
components not only at the time of purchase but also over time.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The spectrum of components within the wider enterprise is vast, with many products focusing on
a single niche within zero trust and relying on other products to provide either data or some
service to another component (e.g., integration of MFA for resource access). Vendors too often
rely on proprietary APIs provided by partner companies rather than standardized, vendorindependent APIs to achieve this integration. The problem with this approach is that these APIs
are proprietary and single-vendor controlled. The controlling vendor can change the API
behavior, and integrators are required to update their products in response. This requires close
partnerships between communities of vendors to ensure early notification of modifications
within APIs, which may affect compatibility between products. This adds an additional burden
on vendors and consumers: vendors need to expend resources to change their products, and
consumers need to apply updates to multiple products when one vendor makes a change to its
proprietary API. Additionally, vendors are required to implement and maintain wrappers for each
partner component to allow maximum compatibility and interoperability. For example, many
MFA product vendors are required to create a different wrapper for each cloud provider or
identity management system to be usable in different kinds of client combinations.
On the customer side, this generates additional problems when developing requirements for
purchasing products. There are no standards that purchasers can rely on to identify compatibility
between products. Hence, it is very difficult to create a multiyear road map for moving into ZTA
because it is impossible to identify a minimum set of compatibility requirements for components.
B.3.4

Emerging Standards that Address Overreliance on Proprietary APIs

As there is no single solution to developing a ZTA, there is no single set of tools or services for a
zero trust enterprise. Thus, it is impossible to have a single protocol or framework that enables an
enterprise to move to a ZTA. Currently, there is a wide variety of models and solutions seeking
to become the leading authority of ZTA.
This indicates that there is an opportunity for a set of open, standardized protocols or frameworks
to be developed to aid organizations in migrating to a ZTA. SDOs like the Internet Engineering
Task Force (IETF) have specified protocols that may be useful in exchanging threat information
(called XMPP-Grid [1]). The Cloud Security Alliance (CSA) has produced a framework for
Software Defined Perimeter (SDP) [2] that may also be useful in ZTA. Efforts should be directed
toward surveying the current state of ZTA-related frameworks or the protocols necessary for a
useful ZTA and toward identifying places where work is needed to produce or improve these
specifications.
B.4

Knowledge Gaps in ZTA and Future Areas of Research

The gaps listed here do not hinder an organization from adopting a ZTA for its enterprise. These
are gray areas in knowledge about operational ZTA environments, and most arise from a lack of
time and experience with mature zero trust deployments. These are areas of future work for
researchers.

B.4.5

ZERO TRUST ARCHITECTURE

Attacker Response to ZTA

A properly implemented ZTA for an enterprise will improve the enterprise’s cybersecurity
posture over traditional network perimeter-based security. The tenets of ZTA aim to reduce the
exposure of resources to attackers and minimize or prevent lateral movement within an
enterprise should a host asset be compromised.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

However, determined attackers will not sit idle but will instead change behavior in the face of
ZTA. The open issue is how the attacks will change. One possibility is that attacks aimed at
stealing credentials will be expanded to target MFA (e.g., phishing, social engineering). Another
possibility is that in a hybrid ZTA/perimeter-based enterprise, attackers will focus on the
business processes that have not had ZTA tenets applied (i.e., follow traditional network
perimeter-based security)—in effect, targeting the low-hanging fruit in an attempt to gain some
foothold in the ZTA business process.
As ZTA matures, more deployments are seen, and experience is gained, the effectiveness of ZTA
in shrinking the attack surface of resources may become apparent. The metrics of success of
ZTA over older cybersecurity strategies will also need to be developed.
B.4.6

User Experience in a ZTA Environment

There has not been a rigorous examination of how end users act in an enterprise that is using a
ZTA. This is mainly due to the lack of large ZTA use cases available for analysis. There have,
however, been studies on how users react to MFA and other security operations that are part of a
ZTA enterprise, and this work could form the basis of predicting end user experience and
behavior when using ZTA workflows in an enterprise.
One set of studies that can predict how ZTA affects end user experience is the work done on the
use of MFA in enterprises and security fatigue. Security fatigue [3] is the phenomenon wherein
end users are confronted with so many security policies and challenges that it begins to impact
their productivity in a negative way. Other studies show that MFA may alter user behavior, but
the overall change is mixed [4] [5]. Some users readily accept MFA if the process is streamlined
and involves devices they are used to using or having with them (e.g., applications on a
smartphone). However, some users resent having to use personally-owned devices for business
processes or feel that they are being constantly monitored for possible violations of IT policies.
B.4.7

Resilience of ZTA to Enterprise and Network Disruption

The survey of the ZTA vendor ecosystem displayed the wide range of infrastructure that an
enterprise deploying a ZTA would need to consider. As previously noted, there is no single
provider of a full zero trust solution at this time. As a result, enterprises will purchase several
different services and products, which can lead to a web of dependencies for components. If one
vital component is disrupted or unreachable, there could be a cascade of failures that impact one
or multiple business processes.
Most products and services surveyed relied on a cloud presence to provide robustness, but even
cloud services have been known to become unreachable through either an attack or simple error.
When this happens, key components used to make access decisions may be unreachable or may

ZERO TRUST ARCHITECTURE

not be able to communicate with other components. For example, PE and PA components
located in a cloud may be reachable during a distributed denial-of-service (DDoS) attack but may
not be able to reach all PEPs located with resources. Research is needed on discovering the
possible choke points of ZTA deployment models and the impact on network operations when a
ZTA component is unreachable or has limited reachability.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-207

The continuity of operations (COOP) plans for an enterprise will likely need revision when
adopting a ZTA. A ZTA makes many COOP factors easier as remote workers may have the
same access to resources that they had on-premises. However, policies like MFA may also have
a negative impact if users are not properly trained or lack experience. Users may forget or not
have access to tokens and enterprise devices during an emergency, and that will impact the speed
and effectiveness of enterprise business processes.
B.5

References

[1]

Cam-Winget N (ed.), Appala S, Pope S, Saint-Andre P (2019) Using
Extensible Messaging and Presence Protocol (XMPP) for Security Information
Exchange. (Internet Engineering Task Force (IETF)), IETF Request for
Comments (RFC) 8600. https://doi.org/10.17487/RFC8600

[2]

Software Defined Perimeter Working Group “SDP Specification 1.0” Cloud
Security Alliance. April 2014.

[3]

Stanton B, Theofanos MF, Spickard Prettyman S, Furman S (2016) Security
Fatigue. IT Professional 18(5):26-32. https://doi.org/10.1109/MITP.2016.84

[4]

Strouble D, Shechtman GM, Alsop AS (2009) Productivity and Usability
Effects of Using a Two-Factor Security System. SAIS 2009 Proceedings (AIS,
Charleston, SC), p 37. Available at http://aisel.aisnet.org/sais2009/37

[5]

Weidman J, Grossklags J (2017) I Like It but I Hate It: Employee Perceptions
Towards an Institutional Transition to BYOD Second-Factor Authentication.
Proceedings of the 33rd Annual Computer Security Applications Conference
(ACSAC 2017) (ACM, Orlando, FL), pp 212-224.
https://doi.org/10.1145/3134600.3134629

---

<!-- source: NIST.SP.800-190 (Application Container Security Guide, Public Domain) -->

NIST Special Publication 800-190

Application Container Security Guide
Murugiah Souppaya
John Morello
Karen Scarfone

This publication is available free of charge from:
https://doi.org/10.6028/NIST.SP.800-190

C O M P U T E R

S E C U R I T Y

NIST Special Publication 800-190

Application Container Security Guide
Murugiah Souppaya
Computer Security Division
Information Technology Laboratory
John Morello
Twistlock
Baton Rouge, Louisiana
Karen Scarfone
Scarfone Cybersecurity
Clifton, Virginia

This publication is available free of charge from:
https://doi.org/10.6028/NIST.SP.800-190

September 2017

U.S. Department of Commerce
Wilbur L. Ross, Jr., Secretary
National Institute of Standards and Technology
Kent Rochford, Acting Under Secretary of Commerce for Standards and Technology and Acting Director

APPLICATION CONTAINER SECURITY GUIDE

Authority
This publication has been developed by NIST in accordance with its statutory responsibilities under the
Federal Information Security Modernization Act (FISMA) of 2014, 44 U.S.C. § 3551 et seq., Public Law
(P.L.) 113-283. NIST is responsible for developing information security standards and guidelines,
including minimum requirements for federal information systems, but such standards and guidelines shall
not apply to national security systems without the express approval of appropriate federal officials
exercising policy authority over such systems. This guideline is consistent with the requirements of the
Office of Management and Budget (OMB) Circular A-130.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Nothing in this publication should be taken to contradict the standards and guidelines made mandatory
and binding on federal agencies by the Secretary of Commerce under statutory authority. Nor should
these guidelines be interpreted as altering or superseding the existing authorities of the Secretary of
Commerce, Director of the OMB, or any other federal official. This publication may be used by
nongovernmental organizations on a voluntary basis and is not subject to copyright in the United States.
Attribution would, however, be appreciated by NIST.
National Institute of Standards and Technology Special Publication 800-190
Natl. Inst. Stand. Technol. Spec. Publ. 800-190, 63 pages (September 2017)
CODEN: NSPUE2
This publication is available free of charge from:
https://doi.org/10.6028/NIST.SP.800-190
Certain commercial entities, equipment, or materials may be identified in this document in order to describe an
experimental procedure or concept adequately. Such identification is not intended to imply recommendation or
endorsement by NIST, nor is it intended to imply that the entities, materials, or equipment are necessarily the best
available for the purpose.
There may be references in this publication to other publications currently under development by NIST in
accordance with its assigned statutory responsibilities. The information in this publication, including concepts and
methodologies, may be used by federal agencies even before the completion of such companion publications. Thus,
until each publication is completed, current requirements, guidelines, and procedures, where they exist, remain
operative. For planning and transition purposes, federal agencies may wish to closely follow the development of
these new publications by NIST.
Organizations are encouraged to review all draft publications during public comment periods and provide feedback
to NIST. Many NIST cybersecurity publications, other than the ones noted above, are available at
https://csrc.nist.gov/publications.

Comments on this publication may be submitted to:
National Institute of Standards and Technology
Attn: Computer Security Division, Information Technology Laboratory
100 Bureau Drive (Mail Stop 8930) Gaithersburg, MD 20899-8930
Email: 800-190comments@nist.gov

All comments are subject to release under the Freedom of Information Act (FOIA).

APPLICATION CONTAINER SECURITY GUIDE

Reports on Computer Systems Technology

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

The Information Technology Laboratory (ITL) at the National Institute of Standards and
Technology (NIST) promotes the U.S. economy and public welfare by providing technical
leadership for the Nation’s measurement and standards infrastructure. ITL develops tests, test
methods, reference data, proof of concept implementations, and technical analyses to advance
the development and productive use of information technology. ITL’s responsibilities include the
development of management, administrative, technical, and physical standards and guidelines for
the cost-effective security and privacy of other than national security-related information in
federal information systems. The Special Publication 800-series reports on ITL’s research,
guidelines, and outreach efforts in information system security, and its collaborative activities
with industry, government, and academic organizations.

Abstract
Application container technologies, also known as containers, are a form of operating system
virtualization combined with application software packaging. Containers provide a portable,
reusable, and automatable way to package and run applications. This publication explains the
potential security concerns associated with the use of containers and provides recommendations
for addressing these concerns.

Keywords
application; application container; application software packaging; container; container security;
isolation; operating system virtualization; virtualization

APPLICATION CONTAINER SECURITY GUIDE

Acknowledgements
The authors wish to thank their colleagues who have reviewed drafts of this document and
contributed to its technical content during its development, in particular Raghuram Yeluri from
Intel Corporation, Paul Cichonski from Cisco Systems, Inc., Michael Bartock and Jeffrey
Cichonski from NIST, and Edward Siewick. The authors also acknowledge the organizations that
provided feedback during the public comment period, including Docker, Motorola Solutions,
StackRox, United States Citizenship and Immigration Services (USCIS), and the US Army.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Audience
The intended audience for this document is system and security administrators, security program
managers, information system security officers, application developers, and others who have
responsibilities for or are otherwise interested in the security of application container
technologies.
This document assumes that readers have some operating system, networking, and security
expertise, as well as expertise with virtualization technologies (hypervisors and virtual
machines). Because of the constantly changing nature of application container technologies,
readers are encouraged to take advantage of other resources, including those listed in this
document, for more current and detailed information.

Trademark Information
All registered trademarks or trademarks belong to their respective organizations.

APPLICATION CONTAINER SECURITY GUIDE

Executive Summary
Operating system (OS) virtualization provides a separate virtualized view of the OS to each
application, thereby keeping each application isolated from all others on the server. Each
application can only see and affect itself. Recently, OS virtualization has become increasingly
popular due to advances in its ease of use and a greater focus on developer agility as a key
benefit. Today’s OS virtualization technologies are primarily focused on providing a portable,
reusable, and automatable way to package and run applications (apps). The terms application
container or simply container are frequently used to refer to these technologies.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

The purpose of the document is to explain the security concerns associated with container
technologies and make practical recommendations for addressing those concerns when planning
for, implementing, and maintaining containers. Many of the recommendations are specific to a
particular component or tier within the container technology architecture, which is depicted in
Figure 1.

Figure 1: Container Technology Architecture Tiers and Components

Organizations should follow these recommendations to help ensure the security of their container
technology implementations and usage:
Tailor the organization’s operational culture and technical processes to support the new
way of developing, running, and supporting applications made possible by containers.
The introduction of container technologies might disrupt the existing culture and software
development methodologies within the organization. Traditional development practices, patching
techniques, and system upgrade processes might not directly apply to a containerized
environment, and it is important that employees are willing to adapt to a new model. Staff should
be encouraged to embrace the recommended practices for securely building and operating apps
within containers, as covered in this guide, and the organization should be willing to rethink
existing procedures to take advantage of containers. Education and training covering both the
technology and the operational approach should be offered to anyone involved in the software
development lifecycle.

APPLICATION CONTAINER SECURITY GUIDE

Use container-specific host OSs instead of general-purpose ones to reduce attack surfaces.
A container-specific host OS is a minimalist OS explicitly designed to only run containers, with
all other services and functionality disabled, and with read-only file systems and other hardening
practices employed. When using a container-specific host OS, attack surfaces are typically much
smaller than they would be with a general-purpose host OS, so there are fewer opportunities to
attack and compromise a container-specific host OS. Accordingly, whenever possible,
organizations should use container-specific host OSs to reduce their risk. However, it is
important to note that container-specific host OSs will still have vulnerabilities over time that
require remediation.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Only group containers with the same purpose, sensitivity, and threat posture on a single
host OS kernel to allow for additional defense in depth.
While most container platforms do an effective job of isolating containers from each other and
from the host OS, it may be an unnecessary risk to run apps of different sensitivity levels
together on the same host OS. Segmenting containers by purpose, sensitivity, and threat posture
provides additional defense in depth. By grouping containers in this manner, organizations make
it more difficult for an attacker who compromises one of the groups to expand that compromise
to other groups. This increases the likelihood that compromises will be detected and contained
and also ensures that any residual data, such as caches or local volumes mounted for temp files,
stays within its security zone.
In larger-scale environments with hundreds of hosts and thousands of containers, this grouping
must be automated to be practical to operationalize. Fortunately, container technologies typically
include some notion of being able to group apps together, and container security tools can use
attributes like container names and labels to enforce security policies across them.
Adopt container-specific vulnerability management tools and processes for images to
prevent compromises.
Traditional vulnerability management tools make many assumptions about host durability and
app update mechanisms and frequencies that are fundamentally misaligned with a containerized
model. For example, they often assume that a given server runs a consistent set of apps over
time, but different application containers may actually be run on different servers at any given
time based on resource availability. Further, traditional tools are often unable to detect
vulnerabilities within containers, leading to a false sense of safety. Organizations should use
tools that take the declarative, step-by-step build approach and immutable nature of containers
and images into their design to provide more actionable and reliable results.
These tools and processes should take both image software vulnerabilities and configuration
settings into account. Organizations should adopt tools and processes to validate and enforce
compliance with secure configuration best practices for images. This should include having
centralized reporting and monitoring of the compliance state of each image, and preventing noncompliant images from being run.

APPLICATION CONTAINER SECURITY GUIDE

Consider using hardware-based countermeasures to provide a basis for trusted computing.
Security should extend across all tiers of the container technology. The current way of
accomplishing this is to base security on a hardware root of trust, such as the industry standard
Trusted Platform Module (TPM). Within the hardware root of trust are stored measurements of
the host’s firmware, software, and configuration data. Validating the current measurements
against the stored measurements before booting the host provides assurance that the host can be
trusted. The chain of trust rooted in hardware can be extended to the OS kernel and the OS
components to enable cryptographic verification of boot mechanisms, system images, container
runtimes, and container images. Trusted computing provides a secure way to build, run,
orchestrate, and manage containers.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Use container-aware runtime defense tools.
Deploy and use a dedicated container security solution capable of preventing, detecting, and
responding to threats aimed at containers during runtime. Traditional security solutions, such as
intrusion prevention systems (IPSs) and web application firewalls (WAFs), often do not provide
suitable protection for containers. They may not be able to operate at the scale of containers,
manage the rate of change in a container environment, and have visibility into container activity.
Utilize a container-native security solution that can monitor the container environment and
provide precise detection of anomalous and malicious activity within it.

APPLICATION CONTAINER SECURITY GUIDE

Table of Contents
Executive Summary ..................................................................................................... iv

Introduction ............................................................................................................ 1
1.1 Purpose and Scope ........................................................................................ 1
1.2 Document Structure ........................................................................................ 1

Introduction to Application Containers ................................................................ 3
2.1 Basic Concepts for Application Virtualization and Containers ......................... 3

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

2.2 Containers and the Host Operating System .................................................... 5
2.3 Container Technology Architecture ................................................................. 7
2.3.1 Image Creation, Testing, and Accreditation.......................................... 9
2.3.2 Image Storage and Retrieval ................................................................ 9
2.3.3 Container Deployment and Management ........................................... 10
2.4 Container Uses ............................................................................................. 11

Major Risks for Core Components of Container Technologies ....................... 13
3.1 Image Risks .................................................................................................. 13
3.1.1 Image vulnerabilities ........................................................................... 13
3.1.2 Image configuration defects ............................................................... 13
3.1.3 Embedded malware............................................................................ 14
3.1.4 Embedded clear text secrets .............................................................. 14
3.1.5 Use of untrusted images..................................................................... 14
3.2 Registry Risks ............................................................................................... 14
3.2.1 Insecure connections to registries ...................................................... 14
3.2.2 Stale images in registries ................................................................... 14
3.2.3 Insufficient authentication and authorization restrictions .................... 14
3.3 Orchestrator Risks ........................................................................................ 15
3.3.1 Unbounded administrative access ...................................................... 15
3.3.2 Unauthorized access .......................................................................... 15
3.3.3 Poorly separated inter-container network traffic ................................. 15
3.3.4 Mixing of workload sensitivity levels ................................................... 16
3.3.5 Orchestrator node trust....................................................................... 16
3.4 Container Risks ............................................................................................ 16
3.4.1 Vulnerabilities within the runtime software.......................................... 16

APPLICATION CONTAINER SECURITY GUIDE

3.4.2 Unbounded network access from containers...................................... 16
3.4.3 Insecure container runtime configurations .......................................... 17
3.4.4 App vulnerabilities .............................................................................. 17
3.4.5 Rogue containers ............................................................................... 17
3.5 Host OS Risks .............................................................................................. 17
3.5.1 Large attack surface ........................................................................... 17
3.5.2 Shared kernel ..................................................................................... 18
3.5.3 Host OS component vulnerabilities .................................................... 18
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

3.5.4 Improper user access rights ............................................................... 18
3.5.5 Host OS file system tampering ........................................................... 18

Countermeasures for Major Risks ...................................................................... 19
4.1 Image Countermeasures .............................................................................. 19
4.1.1 Image vulnerabilities ........................................................................... 19
4.1.2 Image configuration defects ............................................................... 19
4.1.3 Embedded malware............................................................................ 20
4.1.4 Embedded clear text secrets .............................................................. 20
4.1.5 Use of untrusted images..................................................................... 20
4.2 Registry Countermeasures ........................................................................... 21
4.2.1 Insecure connections to registries ...................................................... 21
4.2.2 Stale images in registries ................................................................... 21
4.2.3 Insufficient authentication and authorization restrictions .................... 21
4.3 Orchestrator Countermeasures .................................................................... 22
4.3.1 Unbounded administrative access ...................................................... 22
4.3.2 Unauthorized access .......................................................................... 22
4.3.3 Poorly separated inter-container network traffic ................................. 22
4.3.4 Mixing of workload sensitivity levels ................................................... 23
4.3.5 Orchestrator node trust....................................................................... 24
4.4 Container Countermeasures ......................................................................... 24
4.4.1 Vulnerabilities within the runtime software.......................................... 24
4.4.2 Unbounded network access from containers...................................... 24
4.4.3 Insecure container runtime configurations .......................................... 25
4.4.4 App vulnerabilities .............................................................................. 25

APPLICATION CONTAINER SECURITY GUIDE

4.4.5 Rogue containers ............................................................................... 26
4.5 Host OS Countermeasures ........................................................................... 26
4.5.1 Large attack surface ........................................................................... 26
4.5.2 Shared kernel ..................................................................................... 27
4.5.3 Host OS component vulnerabilities .................................................... 27
4.5.4 Improper user access rights ............................................................... 27
4.5.5 Host file system tampering ................................................................. 27
4.6 Hardware Countermeasures ......................................................................... 28
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Container Threat Scenario Examples................................................................. 30
5.1 Exploit of a Vulnerability within an Image...................................................... 30
5.2 Exploit of the Container Runtime .................................................................. 30
5.3 Running a Poisoned Image ........................................................................... 30

Container Technology Life Cycle Security Considerations ............................. 32
6.1 Initiation Phase ............................................................................................. 32
6.2 Planning and Design Phase .......................................................................... 32
6.3 Implementation Phase .................................................................................. 33
6.4 Operations and Maintenance Phase ............................................................. 34
6.5 Disposition Phase ......................................................................................... 35

Conclusion ........................................................................................................... 36
List of Appendices

Appendix A— NIST Resources for Securing Non-Core Components .................... 38
Appendix B— NIST SP 800-53 and NIST Cybersecurity Framework Security
Controls Related to Container Technologies ........................................................... 39
Appendix C— Acronyms and Abbreviations ............................................................ 46
Appendix D— Glossary .............................................................................................. 48
Appendix E— References ........................................................................................... 50
List of Tables and Figures
Figure 1: Container Technology Architecture Tiers and Components .............................iv
Figure 2: Virtual Machine and Container Deployments ................................................... 5
Figure 3: Container Technology Architecture Tiers, Components, and Lifecycle Phases 8
Table 1: NIST Resources for Securing Non-Core Components .................................... 38

APPLICATION CONTAINER SECURITY GUIDE

Table 2: Security Controls from NIST SP 800-53 for Container Technology Security ... 39
Table 3: NIST SP 800-53 Controls Supported by Container Technologies ................... 43
Table 4: NIST Cybersecurity Framework Subcategories Supported by Container
Technologies .......................................................................................................... 43

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Introduction

1.1

Purpose and Scope

APPLICATION CONTAINER SECURITY GUIDE

The purpose of the document is to explain the security concerns associated with application
container technologies and make practical recommendations for addressing those concerns when
planning for, implementing, and maintaining containers. Some aspects of containers may vary
among technologies, but the recommendations in this document are intended to apply to most or
all application container technologies.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

All forms of virtualization other than application containers, such as virtual machines, are
outside the scope of this document.
In addition to application container technologies, the term “container” is used to refer to concepts
such as software that isolates enterprise data from personal data on mobile devices, and software
that may be used to isolate applications from each other on desktop operating systems. While
these may share some attributes with application container technologies, they are out of scope for
this document.
This document assumes readers are already familiar with securing the technologies supporting
and interacting with application container technologies. These include the following:
•
•
•

The layers under application container technologies, including hardware, hypervisors,
and operating systems;
The administrative tools that use the applications within the containers; and
The administrator endpoints used to manage the applications within the containers and
the containers themselves.

Appendix A contains pointers to resources with information on securing these technologies.
Sections 3 and 4 offer additional information on security considerations for container-specific
operating systems. All further discussion of securing the technologies listed above is out of scope
for this document.
1.2

Document Structure

The remainder of this document is organized into the following sections and appendices:
•
•
•
•
•
•

Section 2 introduces containers, including their technical capabilities, technology
architectures, and uses.
Section 3 explains the major risks for the core components of application container
technologies.
Section 4 recommends countermeasures for the risks identified in Section 3.
Section 5 defines threat scenario examples for containers.
Section 6 presents actionable information for planning, implementing, operating, and
maintaining container technologies.
Section 7 provides the conclusion for the document.

•
•
•
•
•

APPLICATION CONTAINER SECURITY GUIDE

Appendix A lists NIST resources for securing non-core components of container
technologies.
Appendix B lists the NIST Special Publication 800-53 security controls and NIST
Cybersecurity Framework subcategories that are most pertinent to application container
technologies, explaining the relevancy of each.
Appendix C provides an acronym and abbreviation list for the document.
Appendix D presents a glossary of selected terms from the document.
Appendix E contains a list of references for the document.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

APPLICATION CONTAINER SECURITY GUIDE

Introduction to Application Containers

This section provides an introduction to containers for server applications (apps). First, it defines
the basic concepts for application virtualization and containers needed to understand the rest of
the document. Next, this section explains how containers interact with the operating system they
run on top of. The next portion of the section illustrates the overall architecture of container
technologies, defining all the major components typically found in a container implementation
and explaining the workflows between components. The last part of the section describes
common uses for containers.
2.1

Basic Concepts for Application Virtualization and Containers

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

NIST Special Publication (SP) 800-125 [1] defines virtualization as “the simulation of the
software and/or hardware upon which other software runs.” Virtualization has been in use for
many years, but it is best known for enabling cloud computing. In cloud environments, hardware
virtualization is used to run many instances of operating systems (OSs) on a single physical
server while keeping each instance separate. This allows more efficient use of hardware and
supports multi-tenancy.
In hardware virtualization, each OS instance interacts with virtualized hardware. Another form of
virtualization known as operating system virtualization has a similar concept; it provides
multiple virtualized OSs above a single actual OS kernel. This approach is often called an OS
container, and various implementations of OS containers have existed since the early 2000s,
starting with Solaris Zone and FreeBSD jails. 1 Support initially became available in Linux in
2008 with the Linux Container (LXC) technology built into nearly all modern distributions. OS
containers are different from the application containers that are the topic of this guide because
OS containers are designed to provide an environment that behaves much like a normal OS in
which multiple apps and services may co-exist.
Recently, application virtualization has become increasingly popular due to advances in its ease
of use and a greater focus on developer agility as a key benefit. In application virtualization, the
same shared OS kernel is exposed virtually to multiple discrete apps. OS components keep each
app instance isolated from all others on the server. In this case, each app sees only the OS and
itself, and is isolated from other apps that may be running on this same OS kernel.
The key difference between OS virtualization and application virtualization is that with
application virtualization, each virtual instance typically runs only a single app. Today’s
application virtualization technologies are primarily focused on providing a portable, reusable,
and automatable way to package and run apps. The terms application container or simply
container are frequently used to refer to these technologies. The term is meant as an analogy to
shipping containers, which provide a standardized way of grouping disparate contents together
while isolating them from each other.

For more information on the concept of jails, see https://www.freebsd.org/doc/handbook/jails.html.

APPLICATION CONTAINER SECURITY GUIDE

Unlike traditional app architectures, which often divide an app into a few tiers (e.g., web, app,
and database) and have a server or VM for each tier, container architectures often have an app
divided into many more components, each with a single well-defined function and typically
running in its own container(s). Each app component runs in a separate container. In application
container technologies, sets of containers that work together to compose an app are referred to as
microservices. With this approach, app deployment is more flexible and scalable. Development
is also simpler because functionality is more self-contained. However, there are many more
objects to manage and secure, which may cause problems for app management and security tools
and processes.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Most application container technologies implement the concept of immutability. In other words,
the containers themselves should be operated as stateless entities that are deployed but not
changed. 2 When a running container needs to be upgraded or have its contents changed, it is
simply destroyed and replaced with a new container that has the updates. This enables
developers and support engineers to make and push changes to apps at a much faster pace.
Organizations may go from deploying a new version of their app every quarter, to deploying new
components weekly or daily. Immutability is a fundamental operational difference between
containers and hardware virtualization. Traditional VMs are typically run as stateful entities that
are deployed, reconfigured, and upgraded throughout their life. Legacy security tools and
processes often assume largely static operations and may need to be adjusted to adapt to the rate
of change in containerized environments.
The immutable nature of containers also has implications for data persistence. Rather than
intermingling the app with the data it uses, containers stress the concept of isolation. Data
persistence should be achieved not through simple writes to the container root file system, but
instead by using external, persistent data stores such as databases or cluster-aware persistent
volumes. The data containers use should be stored outside of the containers themselves so that
when the next version of an app replaces the containers running the existing version, all data is
still available to the new version.
Modern container technologies have largely emerged along with the adoption of development
and operations (DevOps) practices that seek to increase the integration between building and
running apps, emphasizing close coordination between development and operational teams. 3 The
portable and declarative nature of containers is particularly well suited to these practices because
they allow an organization to have great consistency between development, test, and production
environments. Organizations often utilize continuous integration processes to put their apps into
containers directly in the build process itself, such that from the very beginning of the app’s
lifecycle, there is guaranteed consistency of its runtime environment. Container images—
packages containing the files required to run containers—are typically designed to be portable
across machines and environments, so that an image created in a development lab can be easily
moved to a test lab for evaluation, then copied into a production environment to run without
needing to make any modifications. The downside of this is that the security tools and processes

Note that while containers make immutability practical and realistic, they do not require it, so organizations need to adapt
their operational practices to take advantage of it.
This document refers to tasks performed by DevOps personas. The references to these personas are focused on the types of
job tasks being performed, not on strict titles or team organizational structures.

APPLICATION CONTAINER SECURITY GUIDE

used to protect containers should not make assumptions about specific cloud providers, host OSs,
network topologies, or other aspects of the container runtime environment which may frequently
change. Even more critically, security should be consistent across all these environments and
throughout the app lifecycle from development to test to production.
Recently, projects such as Docker [2] and rkt [3] have provided additional functionality designed
to make OS component isolation features easier to use and scale. Container technologies are also
available on the Windows platform beginning with Windows Server 2016. The fundamental
architecture of all these implementations is consistent enough so that this document can discuss
containers in detail while remaining implementation agnostic.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

2.2

Containers and the Host Operating System

Explaining the deployment of apps within containers is made easier by comparing it with the
deployment of apps within virtual machines (VMs) from hardware virtualization technologies,
which many readers are already familiar with. Figure 2 shows the VM deployment on the left, a
container deployment without VMs (installed on “bare metal”) in the middle, and a container
deployment that runs within a VM on the right.

Figure 2: Virtual Machine and Container Deployments

Both VMs and containers allow multiple apps to share the same physical infrastructure, but they
use different methods of separation. VMs use a hypervisor that provides hardware-level isolation
of resources across VMs. Each VM sees its own virtual hardware and includes a complete guest
OS in addition to the app and its data. VMs allow different OSs, such as Linux and Windows, to
share the same physical hardware.
With containers, multiple apps share the same OS kernel instance but are segregated from each
other. The OS kernel is part of what is called the host operating system. The host OS sits below
the containers and provides OS capabilities to them. Containers are OS-family specific; a Linux
host can only run containers built for Linux, and a Windows host can only run Windows

APPLICATION CONTAINER SECURITY GUIDE

containers. Also, a container built for one OS family should run on any recent OS from that
family.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

There are two general categories of host OSs used for running containers. General-purpose OSs
like Red Hat Enterprise Linux, Ubuntu, and Windows Server can be used for running many
kinds of apps and can have container-specific functionality added to them. Container-specific
OSs, like CoreOS Container Linux [4], Project Atomic [5], and Google Container-Optimized OS
[6] are minimalistic OSs explicitly designed to only run containers. They typically do not come
with package managers, they have only a subset of the core administration tools, and they
actively discourage running apps outside containers. Often, a container-specific OS uses a readonly file system design to reduce the likelihood of an attacker being able to persist data within it,
and it also utilizes a simplified upgrade process since there is little concern around app
compatibility.
Every host OS used for running containers has binaries that establish and maintain the
environment for each container, also known as the container runtime. The container runtime
coordinates multiple OS components that isolate resources and resource usage so that each
container sees its own dedicated view of the OS and is isolated from other containers running
concurrently. Effectively, the containers and the host OS interact through the container runtime.
The container runtime also provides management tools and application programming interfaces
(APIs) to allow DevOps personnel and others to specify how to run containers on a given host.
The runtime eliminates the need to manually create all the necessary configurations and
simplifies the process of starting, stopping, and operating containers. Examples of runtimes
include Docker [2], rkt [3], and the Open Container Initiative Daemon [7].
Examples of technical capabilities the container runtime ensures the host OS provides include
the following:
•

•

Namespace isolation limits which resources a container may interact with. This includes
file systems, network interfaces, interprocess communications, host names, user
information, and processes. Namespace isolation ensures that apps and processes inside a
container only see the physical and virtual resources allocated to that container. For
example, if you run ‘ps –A’ inside a container running Apache on a host with many other
containers running other apps, you would only see httpd listed in the results. Namespace
isolation provides each container with its own networking stack, including unique
interfaces and IP addresses. Containers on Linux use technologies like masked process
identities to achieve namespace isolation, whereas on Windows, object namespaces are
used.
Resource allocation limits how much of a host’s resources a given container can
consume. For example, if your host OS has 10 gigabytes (GB) of total memory, you may
wish to allocate 1 GB each to nine separate containers. No container should be able to
interfere with the operations of another container, so resource allocation ensures that each
container can only utilize the amount of resources assigned to it. On Linux, this is

•

APPLICATION CONTAINER SECURITY GUIDE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

accomplished primarily with control groups (cgroups) 4, whereas on Windows job objects
serve a similar purpose.
Filesystem virtualization allows multiple containers to share the same physical storage
without the ability to access or alter the storage of other containers. While arguably
similar to namespace isolation, filesystem virtualization is called out separately because it
also often involves optimizations to ensure that containers are efficiently using the host’s
storage through techniques like copy-on-write. For example, if multiple containers using
the same image are running Apache on a single host, filesystem virtualization ensures
that there is only one copy of the httpd binary stored on disk. If one of the containers
modifies files within itself, only the specifically changed bits will be written to disk, and
those changes will only be visible to the container that executed them. On Linux, these
capabilities are provided by technologies like the Advanced Multi-Layered Unification
Filesystem (AUFS), whereas on Windows they are an extension of the NT File System
(NTFS).

The technical capabilities of containers vary by host OS family. Containers are fundamentally a
mechanism to give each app a unique view of a single OS, so the tools for achieving this
separation are largely OS family-dependent. For example, the methods used to isolate processes
from each other differ between Linux and Windows. However, while the underlying
implementation may be different, commonly used container runtimes provide a common
interface format that largely abstracts these differences from users.
While containers provide a strong degree of isolation, they do not offer as clear and concrete of a
security boundary as a VM. Because containers share the same kernel and can be run with
varying capabilities and privileges on a host, the degree of segmentation between them is far less
than that provided to VMs by a hypervisor. Thus, carelessly configured environments can result
in containers having the ability to interact with each other and the host far more easily and
directly than multiple VMs on the same host.
Although containers are sometimes thought of as the next phase of virtualization, surpassing
hardware virtualization, the reality for most organizations is less about revolution than evolution.
Containers and hardware virtualization not only can, but very frequently do, coexist well and
actually enhance each other’s capabilities. VMs provide many benefits, such as strong isolation,
OS automation, and a wide and deep ecosystem of solutions. Organizations do not need to make
a choice between containers and VMs. Instead, organizations can continue to use VMs to deploy,
partition, and manage their hardware, while using containers to package their apps and utilize
each VM more efficiently.
2.3

Container Technology Architecture

Figure 3 shows the five tiers of the container technology architecture:

cgroups are collections of processes that can be managed independently, giving the kernel the software-based ability to
meter subsystems such as memory, processor usage, and disk I/O. Administrators can control these subsystems either
manually or programmatically.

APPLICATION CONTAINER SECURITY GUIDE

1. Developer systems (generate images and send them to testing and accreditation)
2. Testing and accreditation systems (validate and verify the contents of images, sign
images, and send images to the registry)
3. Registries (store images and distribute images to the orchestrator upon request)
4. Orchestrators (convert images into containers and deploy containers to hosts)
5. Hosts (run and stop containers as directed by the orchestrator)

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Figure 3: Container Technology Architecture Tiers, Components, and Lifecycle Phases

Although there are many administrator system personas involved in the overall process, the
figure depicts only the administrator systems for the internal registry and the orchestrator.
The systems in gray (developer systems, testing and accreditation system, and administrator
systems) are outside the scope of the container technology architecture, but they do have
important interactions with it. In most organizations that use containers, the development and test
environments also leverage containers, and this consistency is one of the key benefits of using
containers. This document does not focus on systems in these environments because the
recommendations for securing them are largely the same as those for the production
environment. The systems in green (internal registry, external registry, and orchestrator) are core
components of a container technology architecture. Finally, the systems in orange (hosts with
containers) are where the containers are used.
Another way to understand the container technology architecture is to consider the container
lifecycle phases, which are depicted at the bottom of Figure 3. The three phases are discussed in
more detail below.
Because organizations are typically building and deploying many different apps at once, these
lifecycle phases often occur concurrently within the same organization and should not be seen as
progressive stages of maturity. Instead, think of them as cycles in an engine that is continuously
running. In this metaphor, each app is a cylinder within the engine, and different apps may be at
different phases of this lifecycle at the same time.

2.3.1

APPLICATION CONTAINER SECURITY GUIDE

Image Creation, Testing, and Accreditation

In the first phase of the container lifecycle, an app’s components are built and placed into an
image (or perhaps into multiple images). An image is a package that contains all the files
required to run a container. For example, an image to run Apache would include the httpd binary,
along with associated libraries and configuration files. An image should only include the
executables and libraries required by the app itself; all other OS functionality is provided by the
OS kernel within the underlying host OS. Images often use techniques like layering and copy-onwrite (in which shared master images are read only and changes are recorded to separate files) to
minimize their size on disk and improve operational efficiency.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Because images are built in layers, the underlying layer upon which all other components are
added is often called the base layer. Base layers are typically minimalistic distributions of
common OSs like Ubuntu and Windows Nano Server with the OS kernel omitted. Users begin
building their full images by starting with one of these base layers, then adding application
frameworks and their own custom code to develop a fully deployable image of their unique app.
Container runtimes support using images from within the same OS family, even if the specific
host OS version is dissimilar. For example, a Red Hat host running Docker can run images
created on any Linux base layer, such as Alpine or Ubuntu. However, it cannot run images
created with a Windows base layer.
The image creation process is managed by developers responsible for packaging an app for
handoff to testing. Image creation typically uses build management and automation tools, such as
Jenkins [8] and TeamCity [9], to assist with what is called the “continuous integration” process.
These tools take the various libraries, binaries, and other components of an app, perform testing
on them, and then assemble images out of them based on the developer-created manifest that
describes how to build an image for the app.
Most container technologies have a declarative way of describing the components and
requirements for the app. For example, an image for a web server would include not only the
executables for the web server, but also some machine-parseable data to describe how the web
server should run, such as the ports it listens on or the configuration parameters it uses.
After image creation, organizations typically perform testing and accreditation. For example, test
automation tools and personnel would use the images built to validate the functionality of the
final form application, and security teams would perform accreditation on these same images.
The consistency of building, testing, and accrediting exactly the same artifacts for an app is one
of the key operational and security benefits of containers.
2.3.2

Image Storage and Retrieval

Images are typically stored in central locations to make it easy to control, share, find, and reuse
them across hosts. Registries are services that allow developers to easily store images as they are
created, tag and catalog images for identification and version control to aid in discovery and
reuse, and find and download images that others have created. Registries may be self-hosted or
consumed as a service. Examples of registries include Amazon EC2 Container Registry [10],
Docker Hub [11], Docker Trusted Registry [12], and Quay Container Registry [13].

APPLICATION CONTAINER SECURITY GUIDE

Registries provide APIs that enable automating common image-related tasks. For example,
organizations may have triggers in the image creation phase that automatically push images to a
registry once tests pass. The registry may have further triggers that automate the deployment of
new images once they have been added. This automation enables faster iteration on projects with
more consistent results.
Once stored in a registry, images can be easily pulled and then run by DevOps personas across
any environment in which they run containers. This is another example of the portability benefits
of containers; image creation may occur in a public cloud provider, which pushes an image to a
registry hosted in a private cloud, which is then used to distribute images for running the app in a
third location.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

2.3.3

Container Deployment and Management

Tools known as orchestrators enable DevOps personas or automation working on their behalf to
pull images from registries, deploy those images into containers, and manage the running
containers. This deployment process is what actually results in a usable version of the app,
running and ready to respond to requests. When an image is deployed into a container, the image
itself is not changed, but instead a copy of it is placed within the container and transitioned from
being a dormant set of app code to a running instance of the app. Examples of orchestrators are
Kubernetes [14], Mesos [15], and Docker Swarm [16].
Note that a small, simple container implementation could omit a full-fledged orchestrator.
Orchestrators may also be circumvented or unnecessary in other circumstances. For example, a
host could directly contact a registry in order to pull an image from it for a container runtime. To
simplify the discussions in this publication, the use of an orchestrator will be assumed.
The abstraction provided by an orchestrator allows a DevOps persona to simply specify how
many containers need to be running a given image and what resources, such as memory,
processing, and disk need to be allocated to each. The orchestrator knows the state of each host
within the cluster, including what resources are available for each host, and determines which
containers will run on which hosts. The orchestrator then pulls the required images from the
registry and runs them as containers with the designated resources.
Orchestration tools are also responsible for monitoring container resource consumption, job
execution, and machine health across hosts. Depending on its configuration, an orchestrator may
automatically restart containers on new hosts if the hosts they were initially running on failed.
Many orchestrators enable cross-host container networking and service discovery. Most
orchestrators also include a software-defined networking (SDN) component known as an overlay
network that can be used to isolate communication between apps that share the same physical
network.
When apps in containers need to be updated, the existing containers are not changed, but rather
they are destroyed and new containers created from updated images. This is a key operational
difference with containers: the baseline software from the initial deployment should not change
over time, and updates are done by replacing the entire image at once. This approach has
significant potential security benefits because it enables organizations to build, test, validate, and

APPLICATION CONTAINER SECURITY GUIDE

deploy exactly the same software in exactly the same configuration in each phase. As updates are
made to apps, organizations can ensure that the most recent versions are used, typically by
leveraging orchestrators. Orchestrators are usually configured to pull the most up-to-date version
of an image from the registry so that the app is always up-to-date. This “continuous delivery”
automation enables developers to simply build a new version of the image for their app, test the
image, push it to the registry, and then rely on the automation tools to deploy it to the target
environment.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

This means that all vulnerability management, including patches and configuration settings, is
typically taken care of by the developer when building a new image version. With containers,
developers are largely responsible for the security of apps and images instead of the operations
team. This change in responsibilities often requires much greater coordination and cooperation
among personnel than was previously necessary. Organizations adopting containers should
ensure that clear process flows and team responsibilities are established for each stakeholder
group.
Container management includes security management and monitoring. However, security
controls designed for non-container environments are often not well suited for use with
containers. For example, consider security controls that take IP addresses into account. This
works well for VMs and bare metal servers with static IP addresses that remain the same for
months or years. Conversely, containers are typically allocated IP addresses by orchestrators, and
because containers are created and destroyed much more frequently than VMs, these IP
addresses change frequently over time as well. This makes it difficult or impossible to protect
containers using security techniques that rely on static IP addresses, such as firewall rulesets
filtering traffic based on IP address. Additionally, a container network can include
communications between containers on the same node, across different nodes, and even across
clouds.
2.4

Container Uses

Like any other technology, containers are not a panacea. They are a valuable tool for many
scenarios, but are not necessarily the best choice for every scenario. For example, an
organization with a large base of legacy off-the-shelf software is unlikely to be able to take
advantage of containers for running most of that software since the vendors may not support it.
However, most organizations will have multiple valuable uses for containers. Examples include:
•

•

Agile development, where apps are frequently updated and deployed. The portability and
declarative nature of containers makes these frequent updates more efficient and easier to
test. This allows organizations to accelerate their innovation and deliver software more
quickly. This also allows vulnerabilities in app code to be fixed and the updated software
tested and deployed much faster.
Environmental consistency and compartmentalization, where developers can have
identical yet separate environments for building, testing, and running the app. Containers
give developers the ability to run the entirety of an exact copy of a production app locally
on a development laptop system, limiting the need for coordination and sharing of testing
environments as well as eliminating the hassle of stale testing environments.

•

•

APPLICATION CONTAINER SECURITY GUIDE

‘Scale out’ scenarios, where an app may need to have many new instances deployed or
decommissioned quickly depending on the load at a given point in time. The
immutability of containers makes it easier to reliably scale out instances, knowing that
each instance is exactly like all the others. Further, because containers are typically
stateless, it is easier to decommission them when they are no longer needed.
Cloud-native apps, where developers can build for a microservices architecture from the
beginning, ensuring more efficient iteration of the app and simplified deployment.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Containers provide additional benefits; for example, they can increase the effectiveness of build
pipelines due to the immutable nature of container images. Containers shift the time and location
of production code installation. In non-container systems, app installation happens in production
(i.e., at server runtime), typically by running hand-crafted scripts that manage installation of app
code (e.g., programming language runtime, dependent third-party libraries, init scripts, and OS
tools) on servers. This means that any tests running in a pre-production build pipeline (and on
developers’ workstations) are not testing the actual production artifact, but a best-guess
approximation contained in the build system. This approximation of production tends to drift
from production over time, especially if the teams managing production and the build system are
different. This scenario is the embodiment of the “it works on my machine” problem.
With container technologies, the build system installs the app within the image it creates (i.e., at
compile-time). The image is an immutable snapshot of all userspace requirements of the app
(i.e., programming language runtime, dependent third-party libraries, init scripts, and OS tools).
In production the container image constructed by the build system is simply downloaded and
run. This solves the “works on my machine” problem since the developer, build system, and
production all run the same immutable artifact.
Modern container technologies often also emphasize reuse, such that a container image created
by one developer can be easily shared and reused by other developers, either within the same
organization or among other organizations. Registry services provide centralized image sharing
and discovery services to make it easy for developers to find and reuse software created by
others. This ease of use is also leading many popular software vendors and projects to use
containers as a way to make it easy for customers to find and quickly run their software. For
example, rather than directly installing an app like MongoDB on the host OS, a user can simply
run a container image of MongoDB. Further, since the container runtime isolates containers from
one another and the host OS, these apps can be run more safely and reliably, and users do not
have to worry about them disturbing the underlying host OS.

APPLICATION CONTAINER SECURITY GUIDE

Major Risks for Core Components of Container Technologies

This section identifies and analyzes major risks for the core components of container
technologies—images, registries, orchestrators, containers, and host OSs. Because the analysis
looks at core components only, it is applicable to most container deployments regardless of
container technology, host OS platform, or location (public cloud, private cloud, etc.) Two types
of risks are considered:

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

1. Compromise of an image or container. This risk was evaluated using the data-centric
system threat modeling approach described in NIST SP 800-154 [17]. The primary “data”
to protect is the images and containers, which may hold app files, data files, etc. The
secondary data to protect is container data within shared host resources such as memory,
storage, and network interfaces.
2. Misuse of a container to attack other containers, the host OS, other hosts, etc.
All other risks involving the core components, as well as risks involving non-core container
technology components, including developer systems, testing and accreditation systems,
administrator systems, and host hardware and virtual machine managers, are outside the scope of
this document. Appendix A contains pointers to general references for securing non-core
container technology components.
3.1

Image Risks

3.1.1

Image vulnerabilities

Because images are effectively static archive files that include all the components used to run a
given app, components within an image may be missing critical security updates or are otherwise
outdated. An image created with fully up-to-date components may be free of known
vulnerabilities for days or weeks after its creation, but at some time vulnerabilities will be
discovered in one or more image components, and thus the image will no longer be up-to-date.
Unlike traditional operational patterns in which deployed software is updated ‘in the field’ on the
hosts it runs on, with containers these updates must be made upstream in the images themselves,
which are then redeployed. Thus, a common risk in containerized environments is deployed
containers having vulnerabilities because the version of the image used to generate the containers
has vulnerabilities.
3.1.2

Image configuration defects

In addition to software defects, images may also have configuration defects. For example, an
image may not be configured with a specific user account to “run as” and thus run with greater
privileges than needed. As another example, an image may include an SSH daemon, which
exposes the container to unnecessary network risk. Much like in a traditional server or VM,
where a poor configuration can still expose a fully up-to-date system to attack, so too can a
poorly configured image increase risk even if all the included components are up-to-date.

3.1.3

APPLICATION CONTAINER SECURITY GUIDE

Embedded malware

Because images are just collections of files packaged together, malicious files could be included
intentionally or inadvertently within them. Such malware would have the same capabilities as
any other component within the image and thus could be used to attack other containers or hosts
within the environment. A possible source of embedded malware is the use of base layers and
other images provided by third parties of which the full provenance is not known.
3.1.4

Embedded clear text secrets

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Many apps require secrets to enable secure communication between components. For example, a
web app may need a username and password to connect to a backend database. Other examples
of embedded secrets include connection strings, SSH private keys, and X.509 private keys.
When an app is packaged into an image, these secrets can be embedded directly into the image
file system. However, this practice creates a security risk because anyone with access to the
image can easily parse it to learn these secrets.
3.1.5

Use of untrusted images

One of the most common high-risk scenarios in any environment is the execution of untrusted
software. The portability and ease of reuse of containers increase the temptation for teams to run
images from external sources that may not be well validated or trustworthy. For example, when
troubleshooting a problem with a web app, a user may find another version of that app available
in an image provided by a third party. Using this externally provided image results in the same
types of risks that external software traditionally has, such as introducing malware, leaking data,
or including components with vulnerabilities.
3.2

Registry Risks

3.2.1

Insecure connections to registries

Images often contain sensitive components like an organization’s proprietary software and
embedded secrets. If connections to registries are performed over insecure channels, the contents
of images are subject to the same confidentiality risks as any other data transmitted in the clear.
There is also an increased risk of man-in-the-middle attacks that could intercept network traffic
intended for registries and steal developer or administrator credentials within that traffic, provide
fraudulent or outdated images to orchestrators, etc.
3.2.2

Stale images in registries

Because registries are typically the source location for all the images an organization deploys,
over time the set of images they store can include many vulnerable, out-of-date versions. While
these vulnerable images do not directly pose a threat simply by being stored in the registry, they
increase the likelihood of accidental deployment of a known-vulnerable version.
3.2.3

Insufficient authentication and authorization restrictions

Because registries may contain images used to run sensitive or proprietary apps and to access
sensitive data, insufficient authentication and authorization requirements can lead to intellectual

APPLICATION CONTAINER SECURITY GUIDE

property loss and expose significant technical details about an app to an attacker. Even more
critically, because registries are typically trusted as a source of valid, approved software,
compromise of a registry can potentially lead to compromise of downstream containers and
hosts.
3.3

Orchestrator Risks

3.3.1

Unbounded administrative access

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Historically, many orchestrators were designed with the assumption that all users interacting
with them would be administrators and those administrators should have environment-wide
control. However, in many cases, a single orchestrator may run many different apps, each
managed by different teams, and with different sensitivity levels. If the access provided to users
and groups is not scoped to their specific needs, a malicious or careless user could affect or
subvert the operation of other containers managed by the orchestrator.
3.3.2

Unauthorized access

Orchestrators often include their own authentication directory service, which may be separate
from the typical directories already in use within an organization. This can lead to weaker
account management practices and ‘orphaned’ accounts in the orchestrator because these
systems are less rigorously managed. Because many of these accounts are highly privileged
within the orchestrator, compromise of them can lead to systemwide compromise.
Containers typically use data storage volumes that are managed by the orchestration tool and are
not host specific. Because a container may run on any given node within a cluster, the data
required by the app within the container must be available to the container regardless of which
host it is running on. At the same time, many organizations manage data that must be encrypted
at rest to prevent unauthorized access.
3.3.3

Poorly separated inter-container network traffic

In most containerized environments, traffic between individual nodes is routed over a virtual
overlay network. This overlay network is typically managed by the orchestrator and is often
opaque to existing network security and management tools. For example, instead of seeing
database queries being sent from a web server container to a database container on another host,
traditional network filters would only see encrypted packets flowing between two hosts, with no
visibility into the actual container endpoints, nor the traffic being sent. Although an encrypted
overlay network provides many operational and security benefits, it can also create a security
‘blindness’ scenario in which organizations are unable to effectively monitor traffic within their
own networks.
Potentially even more critical is the risk of traffic from different apps sharing the same virtual
networks. If apps of different sensitivity levels, such as a public-facing web site and an internal
treasury management app, are using the same virtual network, sensitive internal apps may be
exposed to greater risk from network attack. For example, if the public-facing web site is
compromised, attackers may be able to use shared networks to attack the treasury app.

3.3.4

APPLICATION CONTAINER SECURITY GUIDE

Mixing of workload sensitivity levels

Orchestrators are typically focused primarily on driving the scale and density of workloads. This
means that, by default, they can place workloads of differing sensitivity levels on the same host.
For example, in a default configuration, an orchestrator may place a container running a publicfacing web server on the same host as one processing sensitive financial data, simply because
that host happens to have the most available resources at the time of deployment. In the case of a
critical vulnerability in the web server, this can put the container processing sensitive financial
data at significantly greater risk of compromise.
3.3.5

Orchestrator node trust

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Maintenance of trust between the nodes in the environment requires special care. The
orchestrator is the most foundational node. Weak orchestrator configurations can expose the
orchestrator and all other container technology components to increased risk. Examples of
possible consequences include:
•
•
•

Unauthorized hosts joining the cluster and running containers
The compromise of a single cluster host implying compromise of the entire cluster—for
example, if the same key pairs used for authentication are shared across all nodes
Communications between the orchestrator and DevOps personnel, administrators, and
hosts being unencrypted and unauthenticated

3.4

Container Risks

3.4.1

Vulnerabilities within the runtime software

While relatively uncommon, vulnerabilities within the runtime software are particularly
dangerous if they allow ‘container escape’ scenarios in which malicious software can attack
resources in other containers and the host OS itself. An attacker may also be able to exploit
vulnerabilities to compromise the runtime software itself, and then alter that software so it allows
the attacker to access other containers, monitor container-to-container communications, etc.
3.4.2

Unbounded network access from containers

By default in most container runtimes, individual containers are able to access each other and the
host OS over the network. If a container is compromised and acting maliciously, allowing this
network traffic may expose other resources in the environment to risk. For example, a
compromised container may be used to scan the network it is connected to in order to find other
weaknesses for an attacker to exploit. This risk is related to that from poorly separated virtual
networks, as discussed in Section 3.3.3, but different because it is focused more on flows from
containers to any outbound destination, not on app “cross talk” scenarios.
Egress network access is more complex to manage in a containerized environment because so
much of the connection is virtualized between containers. Thus, traffic from one container to
another may appear simply as encapsulated packets on the network without directly indicating
the ultimate source, destination, or payload. Tools and operational processes that are not
container aware are not able to inspect this traffic or determine whether it represents a threat.

3.4.3

APPLICATION CONTAINER SECURITY GUIDE

Insecure container runtime configurations

Container runtimes typically expose many configurable options to administrators. Setting them
improperly can lower the relative security of the system. For example, on Linux container hosts,
the set of allowed system calls is often limited by default to only those required for safe
operation of containers. If this list is widened, it may expose containers and the host OS to
increased risk from a compromised container. Similarly, if a container is run in privileged mode,
it has access to all the devices on the host, thus allowing it to essentially act as part of the host
OS and impact all other containers running on it.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Another example of an insecure runtime configuration is allowing containers to mount sensitive
directories on the host. Containers should rarely make changes to the host OS file system and
should almost never make changes to locations that control the basic functionality of the host OS
(e.g., /boot or /etc for Linux containers, C:\Windows for Windows containers). If a compromised
container is allowed to make changes to these paths, it could be used to elevate privileges and
attack the host itself as well as other containers running on the host.
3.4.4

App vulnerabilities

Even when organizations are taking the precautions recommended in this guide, containers may
still be compromised due to flaws in the apps they run. This is not a problem with containers
themselves, but instead is just the manifestation of typical software flaws within a container
environment. For example, a containerized web app may be vulnerable to cross-site scripting
vulnerabilities, and a database front end container may be subject to Structured Query Language
(SQL) injection. When a container is compromised, it can be misused in many ways, such as
granting unauthorized access to sensitive information or enabling attacks against other containers
or the host OS.
3.4.5

Rogue containers

Rogue containers are unplanned or unsanctioned containers in an environment. This can be a
common occurrence, especially in development environments, where app developers may launch
containers as a means of testing their code. If these containers are not put through the rigors of
vulnerability scanning and proper configuration, they may be more susceptible to exploits.
Rogue containers therefore pose additional risk to the organization, especially when they persist
in the environment without the awareness of development teams and security administrators.
3.5

Host OS Risks

3.5.1

Large attack surface

Every host OS has an attack surface, which is the collection of all ways attackers can attempt to
access and exploit the host OS’s vulnerabilities. For example, any network-accessible service
provides a potential entry point for attackers, adding to the attack surface. The larger the attack
surface is, the better the odds are that an attacker can find and access a vulnerability, leading to a
compromise of the host OS and the containers running on top of it.

3.5.2

APPLICATION CONTAINER SECURITY GUIDE

Shared kernel

Container-specific OSs have a much smaller attack surface than that of general-purpose OSs. For
example, they do not contain libraries and package managers that enable a general-purpose OS to
directly run database and web server apps. However, although containers provide strong
software-level isolation of resources, the use of a shared kernel invariably results in a larger
inter-object attack surface than seen with hypervisors, even for container-specific OSs. In other
words, the level of isolation provided by container runtimes is not as high as that provided by
hypervisors.
3.5.3

Host OS component vulnerabilities

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

All host OSs, even container-specific ones, provide foundational system components—for
example, the cryptographic libraries used to authenticate remote connections and the kernel
primitives used for general process invocation and management. Like any other software, these
components can have vulnerabilities and, because they exist low in the container technology
architecture, they can impact all the containers and apps that run on these hosts.
3.5.4

Improper user access rights

Container-specific OSs are typically not optimized to support multiuser scenarios since
interactive user logon should be rare. Organizations are exposed to risk when users log on
directly to hosts to manage containers, rather than going through an orchestration layer. Direct
management enables wide-ranging changes to the system and all containers on it, and can
potentially enable a user that only needs to manage a specific app’s containers to impact many
others.
3.5.5

Host OS file system tampering

Insecure container configurations can expose host volumes to greater risk of file tampering. For
example, if a container is allowed to mount sensitive directories on the host OS, that container
can then change files in those directories. These changes could impact the stability and security
of the host and all other containers running on it.

APPLICATION CONTAINER SECURITY GUIDE

Countermeasures for Major Risks

This section recommends countermeasures for the major risks identified in Section 3.
4.1

Image Countermeasures

4.1.1

Image vulnerabilities

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

There is a need for container technology-specific vulnerability management tools and processes.
Traditional vulnerability management tools make many assumptions about host durability and
app update mechanisms and frequencies that are fundamentally misaligned with a containerized
model. These tools are often unable to detect vulnerabilities within containers, leading to a false
sense of safety.
Organizations should use tools that take the pipeline-based build approach and immutable nature
of containers and images into their design to provide more actionable and reliable results. Key
aspects of effective tools and processes include:
1. Integration with the entire lifecycle of images, from the beginning of the build process, to
whatever registries the organization is using, to runtime.
2. Visibility into vulnerabilities at all layers of the image, not just the base layer of the
image but also application frameworks and custom software the organization is using.
Visibility should be centralized across the organization and provide flexible reporting and
monitoring views aligned with organizations’ business processes.
3. Policy-driven enforcement; organizations should be able to create “quality gates” at each
stage of the build and deployment process to ensure that only images that meet the
organization’s vulnerability and configuration policies are allowed to progress. For
example, organizations should be able to configure a rule in the build process to prevent
the progression of images that include vulnerabilities with Common Vulnerability
Scoring System (CVSS) [18] ratings above a selected threshold.
4.1.2

Image configuration defects

Organizations should adopt tools and processes to validate and enforce compliance with secure
configuration best practices. For example, images should be configured to run as non-privileged
users. Tools and processes that should be adopted include:
1. Validation of image configuration settings, including vendor recommendations and thirdparty best practices.
2. Ongoing, continuously updated, centralized reporting and monitoring of image
compliance state to identify weaknesses and risks at the organizational level.
3. Enforcement of compliance requirements by optionally preventing the running of noncompliant images.
4. Use of base layers from trusted sources only, frequent updates of base layers, and
selection of base layers from minimalistic technologies like Alpine Linux and Windows
Nano Server to reduce attack surface areas.

APPLICATION CONTAINER SECURITY GUIDE

A final recommendation for image configuration is that SSH and other remote administration
tools designed to provide remote shells to hosts should never be enabled within containers.
Containers should be run in an immutable manner to derive the greatest security benefit from
their use. Enabling remote access to them via these tools implies a degree of change that violates
this principle and exposes them to greater risk of network-based attack. Instead, all remote
management of containers should be done through the container runtime APIs, which may be
accessed via orchestration tools, or by creating remote shell sessions to the host on which the
container is running.
4.1.3

Embedded malware

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Organizations should continuously monitor all images for embedded malware. The monitoring
processes should include the use of malware signature sets and behavioral detection heuristics
based largely on actual “in the wild” attacks.
4.1.4

Embedded clear text secrets

Secrets should be stored outside of images and provided dynamically at runtime as needed. Most
orchestrators, such as Docker Swarm and Kubernetes, include native management of secrets.
These orchestrators not only provide secure storage of secrets and ‘just in time’ injection to
containers, but also make it much simpler to integrate secret management into the build and
deployment processes. For example, an organization could use these tools to securely provision
the database connection string into a web application container. The orchestrator can ensure that
only the web application container had access to this secret, that it is not persisted to disk, and
that anytime the web app is deployed, the secret is provisioned into it.
Organizations may also integrate their container deployments with existing enterprise secret
management systems that are already in use for storing secrets in non-container environments.
These tools typically provide APIs to retrieve secrets securely as containers are deployed, which
eliminates the need to persist them within images.
Regardless of the tool chosen, organizations should ensure that secrets are only provided to the
specific containers that require them, based on a pre-defined and administrator-controlled setting,
and that secrets are always encrypted at rest and in transit using Federal Information Processing
Standard (FIPS) 140 approved cryptographic algorithms 5 contained in validated cryptographic
modules.
4.1.5

Use of untrusted images

Organizations should maintain a set of trusted images and registries and ensure that only images
from this set are allowed to run in their environment, thus mitigating the risk of untrusted or
malicious components being deployed.
To mitigate these risks, organizations should take a multilayered approach that includes:

For more information on NIST-validated cryptographic implementations, see the Cryptographic Module Validation Program
(CMVP) page at https://csrc.nist.gov/groups/STM/cmvp/.

•
•
•
•
•

APPLICATION CONTAINER SECURITY GUIDE

Capability to centrally control exactly what images and registries are trusted in their
environment;
Discrete identification of each image by cryptographic signature, using a NIST-validated
implementation 6;
Enforcement to ensure that all hosts in the environment only run images from these
approved lists;
Validation of image signatures before image execution to ensure images are from trusted
sources and have not been tampered with; and
Ongoing monitoring and maintenance of these repositories to ensure images within them
are maintained and updated as vulnerabilities and configuration requirements change.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

4.2

Registry Countermeasures

4.2.1

Insecure connections to registries

Organizations should configure their development tools, orchestrators, and container runtimes to
only connect to registries over encrypted channels. The specific steps vary between tools, but the
key goal is to ensure that all data pushed to and pulled from a registry occurs between trusted
endpoints and is encrypted in transit.
4.2.2

Stale images in registries

The risk of using stale images can be mitigated through two primary methods. First,
organizations can prune registries of unsafe, vulnerable images that should no longer be used.
This process can be automated based on time triggers and labels associated with images.
Second, operational practices should emphasize accessing images using immutable names that
specify discrete versions of images to be used. For example, rather than configuring a
deployment job to use the image called my-app, configure it to deploy specific versions of the
image, such as my-app:2.3 and my-app:2.4 to ensure that specific, known good instances of
images are deployed as part of each job.
Another option is using a “latest” tag for images and referencing this tag in deployment
automation. However, because this tag is only a label attached to the image and not a guarantee
of freshness, organizations should be cautious to not overly trust it. Regardless of whether an
organization chooses to use discrete names or to use a “latest” tag, it is critical that processes be
put in place to ensure that either the automation is using the most recent unique name or the
images tagged “latest” actually do represent the most up-to-date versions.
4.2.3

Insufficient authentication and authorization restrictions

All access to registries that contain proprietary or sensitive images should require authentication.
Any write access to a registry should require authentication to ensure that only images from
trusted entities can be added to it. For example, only allow developers to push images to the
specific repositories they are responsible for, rather than being able to update any repository.

For more information on NIST-validated cryptographic implementations, see the Cryptographic Module Validation Program
(CMVP) page at https://csrc.nist.gov/projects/cryptographic-module-validation-program.

APPLICATION CONTAINER SECURITY GUIDE

Organizations should consider federating with existing accounts, such as their own or a cloud
provider’s directory service to take advantage of security controls already in place for those
accounts. All write access to registries should be audited and any read actions for sensitive
images should similarly be logged.
Registries also provide an opportunity to apply context-aware authorization controls to actions.
For example, organizations can configure their continuous integration processes to allow images
to be signed by the authorized personnel and pushed to a registry only after they have passed a
vulnerability scan and compliance assessment. Organizations should integrate these automated
scans into their processes to prevent the promotion and deployment of vulnerable or
misconfigured images.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

4.3

Orchestrator Countermeasures

4.3.1

Unbounded administrative access

Especially because of their wide-ranging span of control, orchestrators should use a least
privilege access model in which users are only granted the ability to perform the specific actions
on the specific hosts, containers, and images their job roles require. For example, members of the
test team should only be given access to the images used in testing and the hosts used for running
them, and should only be able to manipulate the containers they created. Test team members
should have limited or no access to containers used in production.
4.3.2

Unauthorized access

Access to cluster-wide administrative accounts should be tightly controlled as these accounts
provide ability to affect all resources in the environment. Organizations should use strong
authentication methods, such as requiring multifactor authentication instead of just a password.
Organizations should implement single sign-on to existing directory systems where applicable.
Single sign-on simplifies the orchestrator authentication experience, makes it easier for users to
use strong authentication credentials, and centralizes auditing of access, making anomaly
detection more effective.
Traditional approaches for data at rest encryption often involve the use of host-based capabilities
that may be incompatible with containers. Thus, organizations should use tools for encrypting
data used with containers that allow the data to be accessed properly from containers regardless
of the node they are running on. Such encryption tools should provide the same barriers to
unauthorized access and tampering, using the same cryptographic approaches as those defined in
NIST SP 800-111 [19].
4.3.3

Poorly separated inter-container network traffic

Orchestrators should be configured to separate network traffic into discrete virtual networks by
sensitivity level. While per-app segmentation is also possible, for most organizations and use
cases, simply defining networks by sensitivity level provides sufficient mitigation of risk with a
manageable degree of complexity. For example, public-facing apps can share a virtual network,

APPLICATION CONTAINER SECURITY GUIDE

internal apps can use another, and communication between the two should occur through a small
number of well-defined interfaces.
4.3.4

Mixing of workload sensitivity levels

Orchestrators should be configured to isolate deployments to specific sets of hosts by sensitivity
levels. The particular approach for implementing this varies depending on the orchestrator in use,
but the general model is to define rules that prevent high sensitivity workloads from being placed
on the same host as those running lower sensitivity workloads. This can be accomplished
through the use of host ‘pinning’ within the orchestrator or even simply by having separate,
individually managed clusters for each sensitivity level.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

While most container runtime environments do an effective job of isolating containers from each
other and from the host OS, in some cases it may be an unnecessary risk to run apps of different
sensitivity levels together on the same host OS. Segmenting containers by purpose, sensitivity,
and threat posture provides additional defense in depth. Concepts such as application tiering and
network and host segmentation should be taken into consideration when planning app
deployments. For example, suppose a host is running containers for both a financial database and
a public-facing blog. While normally the container runtime will effectively isolate these
environments from each other, there is also a shared responsibility amongst the DevOps teams
for each app to operate them securely and eliminate unnecessary risk. If the blog app were to be
compromised by an attacker, there would be far fewer layers of defense to protect the database if
the two apps are running on the same host.
Thus, a best practice is to group containers together by relative sensitivity and to ensure that a
given host kernel only runs containers of a single sensitivity level. This segmentation may be
provided by using multiple physical servers, but modern hypervisors also provide strong enough
isolation to effectively mitigate these risks. From the previous example, this may mean that the
organization has two sensitivity levels for their containers. One is for financial apps and the
database is included in that group. The other is for web apps and the blog is included in that
group. The organization would then have two pools of VMs that would each host containers of a
single severity level. For example, the host called vm-financial may host the containers running
the financial database as well as the tax reporting software, while a host called vm-web may host
the blog and the public website.
By segmenting containers in this manner, it will be much more difficult for an attacker who
compromises one of the segments to expand that compromise to other segments. An attacker
who compromises a single server would have limited capabilities to perform reconnaissance and
attacks on other containers of a similar sensitivity level and not have any additional access
beyond it. This approach also ensures that any residual data, such as caches or local volumes
mounted for temp files, stays within the data’s security zone. From the previous example, this
zoning would ensure that any financial data cached locally and residually after container
termination would never be available on a host running an app at a lower sensitivity level.
In larger-scale environments with hundreds of hosts and thousands of containers, this
segmentation must be automated to be practical to operationalize. Fortunately, common
orchestration platforms typically include some notion of being able to group apps together, and

APPLICATION CONTAINER SECURITY GUIDE

container security tools can use attributes like container names and labels to enforce security
policies across them. In these environments, additional layers of defense in depth beyond simple
host isolation may also leverage this segmentation. For example, an organization may implement
separate hosting zones or networks to not only isolate these containers within hypervisors but
also to isolate their network traffic more discretely such that traffic for apps of one sensitivity
level is separate from that of other sensitivity levels.
4.3.5

Orchestrator node trust

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Orchestration platforms should be configured to provide features that create a secure
environment for all the apps they run. Orchestrators should ensure that nodes are securely
introduced to the cluster, have a persistent identity throughout their lifecycle, and can also
provide an accurate inventory of nodes and their connectivity states. Organizations should ensure
that orchestration platforms are designed specifically to be resilient to compromise of individual
nodes without compromising the overall security of the cluster. A compromised node must be
able to be isolated and removed from the cluster without disrupting or degrading overall cluster
operations. Finally, organizations should choose orchestrators that provide mutually
authenticated network connections between cluster members and end-to-end encryption of intracluster traffic. Because of the portability of containers, many deployments may occur across
networks organizations do not directly control, so a secure-by-default posture is particularly
important for this scenario.
4.4

Container Countermeasures

4.4.1

Vulnerabilities within the runtime software

The container runtime must be carefully monitored for vulnerabilities, and when problems are
detected, they must be remediated quickly. A vulnerable runtime exposes all containers it
supports, as well as the host itself, to potentially significant risk. Organizations should use tools
to look for Common Vulnerabilities and Exposures (CVEs) vulnerabilities in the runtimes
deployed, to upgrade any instances at risk, and to ensure that orchestrators only allow
deployments to properly maintained runtimes.
4.4.2

Unbounded network access from containers

Organizations should control the egress network traffic sent by containers. At minimum, these
controls should be in place at network borders, ensuring containers are not able to send traffic
across networks of differing sensitivity levels, such as from an environment hosting secure data
to the internet, similar to the patterns used for traditional architectures. However, the virtualized
networking model of inter-container traffic poses an additional challenge.
Because containers deployed across multiple hosts typically communicate over a virtual,
encrypted network, traditional network devices are often blind to this traffic. Additionally,
containers are typically assigned dynamic IP addresses automatically when deployed by
orchestrators, and these addresses change continuously as the app is scaled and load balanced.
Thus, ideally, organizations should use a combination of existing network level devices and
more app-aware network filtering. App-aware tools should be able to not just see the intercontainer traffic, but also to dynamically generate the rules used to filter this traffic based on the

APPLICATION CONTAINER SECURITY GUIDE

specific characteristics of the apps running in the containers. This dynamic rule management is
critical due to the scale and rate of change of containerized apps, as well as their ephemeral
networking topology.
Specifically, app-aware tools should provide the following capabilities:
•
•
•
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

4.4.3

Automated determination of proper container networking surfaces, including both
inbound ports and process-port bindings;
Detection of traffic flows both between containers and other network entities, over both
‘on the wire’ traffic and encapsulated traffic; and
Detection of network anomalies, such as unexpected traffic flows within the
organization’s network, port scanning, or outbound access to potentially dangerous
destinations.
Insecure container runtime configurations

Organizations should automate compliance with container runtime configuration standards.
Documented technical implementation guidance, such as the Center for Internet Security Docker
Benchmark [20], provides details on options and recommended settings, but operationalizing this
guidance depends on automation. Organizations can use a variety of tools to “scan” and assess
their compliance at a point in time, but such approaches do not scale. Instead, organizations
should use tools or processes that continuously assess configuration settings across the
environment and actively enforce them.
Additionally, mandatory access control (MAC) technologies like SELinux [21] and AppArmor
[22] provide enhanced control and isolation for containers running Linux OSs. For example,
these technologies can be used to provide additional segmentation and assurance that containers
should only be able to access specific file paths, processes, and network sockets, further
constraining the ability of even a compromised container to impact the host or other containers.
MAC technologies provide protection at the host OS layer, ensuring that only specific files,
paths, and processes are accessible to containerized apps. Organizations are encouraged to use
the MAC technologies provided by their host OSs in all container deployments.
Secure computing (seccomp) 7 profiles are another mechanism that can be used to constrain the
system-level capabilities containers are allocated at runtime. Common container runtimes like
Docker include default seccomp profiles that drop system calls that are unsafe and typically
unnecessary for container operation. Additionally, custom profiles can be created and passed to
container runtimes to further limit their capabilities. At a minimum, organizations should ensure
that containers are run with the default profiles provided by their runtime and should consider
using additional profiles for high-risk apps.
4.4.4

App vulnerabilities

Existing host-based intrusion detection processes and tools are often unable to detect and prevent
attacks within containers due to the differing technical architecture and operational practices

For more information on seccomp, see https://www.kernel.org/doc/Documentation/prctl/seccomp_filter.txt.

APPLICATION CONTAINER SECURITY GUIDE

previously discussed. Organizations should implement additional tools that are container aware
and designed to operate at the scale and change rate typically seen with containers. These tools
should be able to automatically profile containerized apps using behavioral learning and build
security profiles for them to minimize human interaction. These profiles should then be able to
prevent and detect anomalies at runtime, including events such as:

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

•
•
•
•
•
•
•

Invalid or unexpected process execution,
Invalid or unexpected system calls,
Changes to protected configuration files and binaries,
Writes to unexpected locations and file types,
Creation of unexpected network listeners,
Traffic sent to unexpected network destinations, and
Malware storage or execution.

Containers should also be run with their root filesystems in read-only mode. This approach
isolates writes to specifically defined directories, which can then be more easily monitored by
the aforementioned tools. Furthermore, using read-only filesystems makes the containers more
resilient to compromise since any tampering is isolated to these specific locations and can be
easily separated from the rest of the app.
4.4.5

Rogue containers

Organizations should institute separate environments for development, test, production, and
other scenarios, each with specific controls to provide role-based access control for container
deployment and management activities. All container creation should be associated with
individual user identities and logged to provide a clear audit trail of activity. Further,
organizations are encouraged to use security tools that can enforce baseline requirements for
vulnerability management and compliance prior to allowing an image to be run.
4.5

Host OS Countermeasures

4.5.1

Large attack surface

For organizations using container-specific OSs, the threats are typically more minimal to start
with since the OSs are specifically designed to host containers and have other services and
functionality disabled. Further, because these optimized OSs are designed specifically for
hosting containers, they typically feature read-only file systems and employ other hardening
practices by default. Whenever possible, organizations should use these minimalistic OSs to
reduce their attack surfaces and mitigate the typical risks and hardening activities associated with
general-purpose OSs.
Organizations that cannot use a container-specific OS should follow the guidance in NIST SP
800-123, Guide to General Server Security [23] to reduce the attack surface of their hosts as
much as possible. For example, hosts that run containers should only run containers and not run
other apps, like a web server or database, outside of containers. The host OS should not run
unnecessary system services, such as a print spooler, that increase its attack and patching surface
areas. Finally, hosts should be continuously scanned for vulnerabilities and updates applied

APPLICATION CONTAINER SECURITY GUIDE

quickly, not just to the container runtime but also to lower-level components such as the kernel
that containers rely upon for secure, compartmentalized operation.
4.5.2

Shared kernel

In addition to grouping container workloads onto hosts by sensitivity level, organizations should
not mix containerized and non-containerized workloads on the same host instance. For example,
if a host is running a web server container, it should not also run a web server (or any other app)
as a regularly installed component directly within the host OS. Keeping containerized workloads
isolated to container-specific hosts makes it simpler and safer to apply countermeasures and
defenses that are optimized for protecting containers.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

4.5.3

Host OS component vulnerabilities

Organizations should implement management practices and tools to validate the versioning of
components provided for base OS management and functionality. Even though containerspecific OSs have a much more minimal set of components than general-purpose OSs, they still
do have vulnerabilities and still require remediation. Organizations should use tools provided by
the OS vendor or other trusted organizations to regularly check for and apply updates to all
software components used within the OS. The OS should be kept up to date not only with
security updates, but also the latest component updates recommended by the vendor. This is
particularly important for the kernel and container runtime components as newer releases of
these components often add additional security protections and capabilities beyond simply
correcting vulnerabilities. Some organizations may choose to simply redeploy new OS instances
with the necessary updates, rather than updating existing systems. This approach is also valid,
although it often requires more sophisticated operational practices.
Host OSs should be operated in an immutable manner with no data or state stored uniquely and
persistently on the host and no application-level dependencies provided by the host. Instead, all
app components and dependencies should be packaged and deployed in containers. This enables
the host to be operated in a nearly stateless manner with a greatly reduced attack surface.
Additionally, it provides a more trustworthy way to identify anomalies and configuration drift.
4.5.4

Improper user access rights

Though most container deployments rely on orchestrators to distribute jobs across hosts,
organizations should still ensure that all authentication to the OS is audited, login anomalies are
monitored, and any escalation to perform privileged operations is logged. This makes it possible
to identify anomalous access patterns such as an individual logging on to a host directly and
running privileged commands to manipulate containers.
4.5.5

Host file system tampering

Ensure that containers are run with the minimal set of file system permissions required. Very
rarely should containers mount local file systems on a host. Instead, any file changes that
containers need to persist to disk should be made within storage volumes specifically allocated
for this purpose. In no case should containers be able to mount sensitive directories on a host’s
file system, especially those containing configuration settings for the operating system.

APPLICATION CONTAINER SECURITY GUIDE

Organizations should use tools that can monitor what directories are being mounted by
containers and prevent the deployment of containers that violate these policies.
4.6

Hardware Countermeasures

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Software-based security is regularly defeated, as acknowledged in NIST SP 800-164 [24]. NIST
defines trusted computing requirements in NIST SPs 800-147 [25], 800-155 [26], and 800-164.
To NIST, “trusted” means that the platform behaves as it is expected to: the software inventory is
accurate, the configuration settings and security controls are in place and operating as they
should, and so on. “Trusted” also means that it is known that no unauthorized person has
tampered with the software or its configuration on the hosts. Hardware root of trust is not a
concept unique to containers, but container management and security tools can leverage
attestations for the rest of the container technology architecture to ensure containers are being
run in secure environments.
The currently available way to provide trusted computing is to:
1. Measure firmware, software, and configuration data before it is executed using a Root of
Trust for Measurement (RTM).
2. Store those measurements in a hardware root of trust, like a trusted platform module
(TPM).
3. Validate that the current measurements match the expected measurements. If so, it can be
attested that the platform can be trusted to behave as expected.
TPM-enabled devices can check the integrity of the machine during the boot process, enabling
protection and detection mechanisms to function in hardware, at pre-boot, and in the secure boot
process. This same trust and integrity assurance can be extended beyond the OS and the boot
loader to the container runtimes and apps. Note that while standards are being developed to
enable verification of hardware trust by users of cloud services, not all clouds expose this
functionality to their customers. In cases where technical verification is not provided,
organizations should address hardware trust requirements as part of their service agreements with
cloud providers.
The increasing complexity of systems and the deeply embedded nature of today’s threats means
that security should extend across all container technology components, starting with the
hardware and firmware. This would form a distributed trusted computing model and provide the
most trusted and secure way to build, run, orchestrate, and manage containers.
The trusted computing model should start with measured/secure boot, which provides a verified
system platform, and build a chain of trust rooted in hardware and extended to the bootloaders,
the OS kernel, and the OS components to enable cryptographic verification of boot mechanisms,
system images, container runtimes, and container images. For container technologies, these
techniques are currently applicable at the hardware, hypervisor, and host OS layers, with early
work in progress to apply these to container-specific components.

APPLICATION CONTAINER SECURITY GUIDE

As of this writing, NIST is collaborating with industry partners to build reference architectures
based on commercial off-the-shelf products that demonstrate the trusted computing model for
container environments. 8

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

For more information on previous NIST efforts in this area, see NIST IR 7904, Trusted Geolocation in the Cloud: Proof of
Concept Implementation [27].

APPLICATION CONTAINER SECURITY GUIDE

Container Threat Scenario Examples

To illustrate the effectiveness of the recommended countermeasures from Section 4, consider the
following threat scenario examples for containers.
5.1

Exploit of a Vulnerability within an Image

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

One of the most common threats to a containerized environment is application-level
vulnerabilities in the software within containers. For example, an organization may build an
image based on a common web app. If that app has a vulnerability, it may be used to subvert the
app within the container. Once compromised, the attacker may be able to map other systems in
the environment, attempt to elevate privileges within the compromised container, or abuse the
container for use in attacks on other systems (such as acting as a file dropper or command and
control endpoint).
Organizations that adopt the recommended countermeasures would have multiple layers of
defense in depth against such threats:
1. Detecting the vulnerable image early in the deployment process and having controls in
place to prevent vulnerable images from being deployed would prevent the vulnerability
from being introduced into production.
2. Container-aware network monitoring and filtering would detect anomalous connections
to other containers during the attempt to map other systems.
3. Container-aware process monitoring and malware detection would detect the running of
invalid or unexpected malicious processes and the data they introduce into the
environment.
5.2

Exploit of the Container Runtime

While an uncommon occurrence, if a container runtime were compromised, an attacker could
utilize this access to attack all the containers on the host and even the host itself.
Relevant mitigations for this threat scenario include:
1. The usage of mandatory access control capabilities can provide additional barriers to
ensure that process and file system activity is still segmented within the defined
boundaries.
2. Segmentation of workloads ensures that the scope of the compromise would be limited to
apps of a common sensitivity level that are sharing the host. For example, a compromised
runtime on a host only running web apps would not impact runtimes on other hosts
running containers for financial apps.
3. Security tools that can report on the vulnerability state of runtimes and prevent the
deployment of images to vulnerable runtimes can prevent workloads from running there.
5.3

Running a Poisoned Image

Because images are easily sourced from public locations, often with unknown provenance, an
attacker may embed malicious software within images known to be used by a target. For

APPLICATION CONTAINER SECURITY GUIDE

example, if an attacker determines that a target is active on a discussion board about a particular
project and uses images provided by that project’s web site, the attacker may seek to craft
malicious versions of these images for use in an attack.
Relevant mitigations include:

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

1. Ensuring that only vetted, tested, validated, and digitally signed images are allowed to be
uploaded to an organization’s registries.
2. Ensuring that only trusted images are allowed to run, which will prevent images from
external, unvetted sources from being used.
3. Automatically scanning images for vulnerabilities and malware, which may detect
malicious code such as rootkits embedded within an image.
4. Implementing runtime controls that limit the container's ability to abuse resources,
escalate privileges, and run executables.
5. Using container-level network segmentation to limit the “blast radius” of what the
poisoned image might do.
6. Validating a container runtime operates following least-privilege and least-access
principles.
7. Building a threat profile of the container's runtime. This includes, but is not limited to,
processes, network calls, and filesystem changes.
8. Validating the integrity of images before runtime by leveraging hashes and digital
signatures.
9. Restrict images from being run based on rules establishing acceptable vulnerability
severity levels. For example, prevent images with vulnerabilities that have a Moderate or
higher CVSS rating from being run.

APPLICATION CONTAINER SECURITY GUIDE

Container Technology Life Cycle Security Considerations

It is critically important to carefully plan before installing, configuring, and deploying container
technologies. This helps ensure that the container environment is as secure as possible and is in
compliance with all relevant organizational policies, external regulations, and other
requirements.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

There is a great deal of similarity in the planning and implementation recommendations for
container technologies and virtualization solutions. Section 5 of NIST SP 800-125 [1] already
contains a full set of recommendations for virtualization solutions. Instead of repeating all those
recommendations here, this section points readers to that document and states that, besides the
exceptions listed below, organizations should apply all the NIST SP 800-125 Section 5
recommendations in a container technology context. For example, instead of creating a
virtualization security policy, create a container technology security policy.
This section of the document lists exceptions and additions to the NIST SP 800-125 Section 5
recommendations, grouped by the corresponding phase in the planning and implementation life
cycle.
6.1

Initiation Phase

Organizations should consider how other security policies may be affected by containers and
adjust these policies as needed to take containers into consideration. For example, policies for
incident response (especially forensics) and vulnerability management may need to be adjusted
to take into account the special requirements of containers.
The introduction of container technologies might disrupt the existing culture and software
development methodologies within the organization. To take full advantage of the benefits
containers can provide, the organization’s processes should be tailored to support this new way
of developing, running, and supporting apps. Traditional development practices, patching
techniques, and system upgrade processes might not directly apply to a containerized
environment, and it is important that the employees within the organization are willing to adapt
to a new model. New processes can consider and address any potential culture shock that is
introduced by the technology shift. Education and training can be offered to anyone involved in
the software development lifecycle to allow people to become comfortable with the new way to
build, ship, and run apps.
6.2

Planning and Design Phase

The primary container-specific consideration for the planning and design phase is forensics.
Because containers mostly build on components already present in OSs, the tools and techniques
for performing forensics in a containerized environment are mostly an evolution of existing
practices. The immutable nature of containers and images can actually improve forensic
capabilities because the demarcation between what an image should do and what actually
occurred during an incident is clearer. For example, if a container launched to run a web server
suddenly starts a mail relay, it is very clear that the new process was not part of the original

APPLICATION CONTAINER SECURITY GUIDE

image used to create the container. On traditional platforms, with less separation between the OS
and apps, making this differentiation can be much more difficult.
Organizations that are familiar with process, memory, and disk incident response activities will
find them largely similar when working with containers. However, there are some differences to
keep in mind as well.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Containers typically use a layered file system that is virtualized from the host OS. Directly
examining paths on the hosts typically only reveals the outer boundary of these layers, not the
files and data within them. Thus, when responding to incidents in containerized environments,
users should identify the specific storage provider in use and understand how to properly
examine its contents offline.
Containers are typically connected to each other using virtualized overlay networks. These
overlay networks frequently use encapsulation and encryption to allow the traffic to be routed
over existing networks securely. However, this means that when investigating incidents on
container networks, particularly when doing any live packet analysis, the tools used must be
aware of these virtualized networks and understand how to extract the embedded IP frames from
within them for parsing with existing tools.
Process and memory activity within containers is largely similar to that which would be observed
within traditional apps, but with different parent processes. For example, container runtimes may
spawn all processes within containers in a nested fashion in which the runtime is the top-level
process with first-level descendants per container and second-level descendants for each process
within the container. For example:
├─containerd─┬───┬───[container1─┬─bash]
│
│
│
└─8*[{thread}]]
│
│
├─container2────┬─start.sh─┬─mongod───22*[{mongod}]
│
│
│
│
└─node─┬─4*[{V8 WorkerThread}]
│
│
│
│
└─5*[{node}]
│
│
│
└─8*[{thread}]
│
│
├─container3────┬─mysqld───28*[{mysqld}]
│
│
│
└─8*[{thread}]

6.3

Implementation Phase

After the container technology has been designed, the next step is to implement and test a
prototype of the design before putting the solution into production. Be aware that container
technologies do not offer the types of introspection capabilities that VM technologies do.
NIST SP 800-125 [1] cites several aspects of virtualization technologies that should be evaluated
before production deployment, including authentication, connectivity and networking, app
functionality, management, performance, and the security of the technology itself. In addition to
those, it is important to also evaluate the container technology’s isolation capabilities. Ensure
that processes within the container can access all resources they are permitted to and cannot view
or access any other resources.

APPLICATION CONTAINER SECURITY GUIDE

Implementation may require new security tools that are specifically focused on containers and
cloud-native apps and that have visibility into their operations that traditional tools lack. Finally,
deployment may also include altering the configuration of existing security controls and
technologies, such as security event logging, network management, code repositories, and
authentication servers both to work with containers directly and to integrate with these new
container security tools.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

When the prototype evaluation has been completed and the container technology is ready for
production usage, containers should initially be used for a small number of apps. Problems that
occur are likely to affect multiple apps, so it is helpful to identify these problems early on so they
can be addressed before further deployment. A phased deployment also provides time for
developers and IT staff (e.g., system administrators, help desk) to be trained on its usage and
support.
6.4

Operations and Maintenance Phase

Operational processes that are particularly important for maintaining the security of container
technologies, and thus should be performed regularly, include updating all images and
distributing those updated images to containers to take the place of older images. Other security
best practices, such as performing vulnerability management and updates for other supporting
layers like hosts and orchestrators, are also key ongoing operational tasks. Container security and
monitoring tools should similarly be integrated with existing security information and event
management (SIEM) tools to ensure container-related events flow through the same tools and
processes used to provide security throughout the rest of the environment.
If and when security incidents occur within a containerized environment, organizations should be
prepared to respond with processes and tools that are optimized for the unique aspects of
containers. The core guidance outlined in NIST SP 800-61, Computer Security Incident
Handling Guide [28], is very much applicable for containerized environments as well. However,
organizations adopting containers should ensure they enhance their responses for some of the
unique aspects of container security.
•
•

•

Because containerized apps may be run by a different team than the traditional operations
team, organizations should ensure that whatever teams are responsible for container
operations are brought into the incident response plan and understand their role in it.
As discussed throughout this document, the ephemeral and automated nature of container
management may not be aligned with the asset management policies and tools an
organization has traditionally used. Incident response teams must be able to know the
roles, owners, and sensitivity levels of containers, and be able to integrate this data into
their process.
Clear procedures should be defined to respond to container related incidents. For
example, if a particular image is being exploited, but that image is in use across hundreds
of containers, the response team may need to shut down all of these containers to stop the
attack. While single vulnerabilities have long been able to cause problems across many
systems, with containers, the response may require rebuilding and redeploying a new
image widely, rather than installing a patch to existing systems. This change in response

•

6.5

APPLICATION CONTAINER SECURITY GUIDE

may involve different teams and approvals and should be understood and practiced ahead
of time.
As discussed previously, logging and other forensic data may be stored differently in a
containerized environment. Incident response teams should be familiar with the different
tools and techniques required to gather data and have documented processes specifically
for these environments.
Disposition Phase

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

The ability for containers to be deployed and destroyed automatically based on the needs of an
app allows for highly efficient systems but can also introduce some challenges for records
retention, forensic, and event data requirements. Organizations should make sure that appropriate
mechanisms are in place to satisfy their data retention policies. Examples of issues that should be
addressed are how containers and images should be destroyed, what data should be extracted
from a container before disposal and how that data extraction should be performed, how
cryptographic keys used by a container should be revoked or deleted, etc.
Data stores and media that support the containerized environment should be included in any
disposal plans developed by the organization.

APPLICATION CONTAINER SECURITY GUIDE

Conclusion

Containers represent a transformational change in the way apps are built and run. They do not
necessitate dramatically new security best practices; on the contrary, most important aspects of
container security are refinements of well-established techniques and principles. This document
has updated and expanded general security recommendations to take the risks particular to
container technologies into account.
This document has already discussed some of the differences between securing containers and
securing the same apps in VMs. It is useful to summarize the guidance in this document around
those points.
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

In container environments there are many more entities, so security processes and tools must be
able to scale accordingly. Scale does not just mean the total number of objects supported in a
database, but also how effectively and autonomously policy can be managed. Many
organizations struggle with the burden of managing security across hundreds of VMs. As
container-centric architectures become the norm and these organizations are responsible for
thousands or tens of thousands of containers, their security practices should emphasize
automation and efficiency to keep up.
With containers there is a much higher rate of change, moving from updating an app a few times
a year to a few times a week or even a day. What used to be acceptable to do manually no longer
is. Automation is not just important to deal with the net number of entities, but also with how
frequently those entities change. Being able to centrally express policy and have software
manage enforcement of it across the environment is vital. Organizations that adopt containers
should be prepared to manage this frequency of change. This may require fundamentally new
operational practices and organizational evolution.
The use of containers shifts much of the responsibility for security to developers, so
organizations should ensure their developers have all the information, skills, and tools they need
to make sound decisions. Also, security teams should be enabled to actively enforce quality
throughout the development cycle. Organizations that are successful at this transition gain
security benefit in being able to respond to vulnerabilities faster and with less operational burden
than ever before.
Security must be as portable as the containers themselves, so organizations should adopt
techniques and tools that are open and work across platforms and environments. Many
organizations will see developers build in one environment, test in another, and deploy in a third,
so having consistency in assessment and enforcement across these is key. Portability is also not
just environmental but also temporal. Continuous integration and deployment practices erode the
traditional walls between phases of the development and deployment cycle, so organizations
need to ensure consistent, automated security practices across creation of the image, storage of
the image in registries, and running of the images in containers.
Organizations that navigate these changes can begin to leverage containers to actually improve
their overall security. The immutability and declarative nature of containers enables
organizations to begin realizing the vision of more automated, app-centric security that requires

APPLICATION CONTAINER SECURITY GUIDE

minimal manual involvement and that updates itself as the apps change. Containers are an
enabling capability in organizations moving from reactive, manual, high-cost security models to
those that enable better scale and efficiency, thus lowering risk.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

APPLICATION CONTAINER SECURITY GUIDE

Appendix A—NIST Resources for Securing Non-Core Components

This appendix lists NIST resources for securing non-core container technology components,
including developer systems, testing and accreditation systems, administrator systems, and host
hardware and virtual machine managers. Many more resources are available from other
organizations.
Table 1: NIST Resources for Securing Non-Core Components
Resource Name and URI

Applicability

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

SP 800-40 Revision 3, Guide to Enterprise Patch Management Technologies
https://doi.org/10.6028/NIST.SP.800-40r3

All IT products and systems

SP 800-46 Revision 2, Guide to Enterprise Telework, Remote Access, and Bring
Your Own Device (BYOD) Security
https://doi.org/10.6028/NIST.SP.800-46r2

Client operating systems,
client apps

SP 800-53 Revision 4, Security and Privacy Controls for Federal Information
Systems and Organizations
https://doi.org/10.6028/NIST.SP.800-53r4

All IT products and systems

SP 800-70 Revision 3, National Checklist Program for IT Products: Guidelines for
Checklist Users and Developers
https://doi.org/10.6028/NIST.SP.800-70r3

Server operating systems,
client operating systems,
server apps, client apps

SP 800-83 Revision 1, Guide to Malware Incident Prevention and Handling for
Desktops and Laptops
https://doi.org/10.6028/NIST.SP.800-83r1

Client operating systems,
client apps

SP 800-123, Guide to General Server Security
https://doi.org/10.6028/NIST.SP.800-123

Servers

SP 800-124 Revision 1, Guidelines for Managing the Security of Mobile Devices in
the Enterprise
https://doi.org/10.6028/NIST.SP.800-124r1

Mobile devices

SP 800-125, Guide to Security for Full Virtualization Technologies
https://doi.org/10.6028/NIST.SP.800-125

Hypervisors and virtual
machines

SP 800-125A, Security Recommendations for Hypervisor Deployment (Second
Draft) https://csrc.nist.gov/publications/detail/sp/800-125A/draft

Hypervisors and virtual
machines

SP 800-125B, Secure Virtual Network Configuration for Virtual Machine (VM)
Protection
https://doi.org/10.6028/NIST.SP.800-125B

Hypervisors and virtual
machines

SP 800-147, BIOS Protection Guidelines
https://doi.org/10.6028/NIST.SP.800-147

Client hardware

SP 800-155, BIOS Integrity Measurement Guidelines
https://csrc.nist.gov/publications/detail/sp/800-155/draft

Client hardware

SP 800-164, Guidelines on Hardware-Rooted Security in Mobile Devices
https://csrc.nist.gov/publications/detail/sp/800-164/draft

Mobile devices

APPLICATION CONTAINER SECURITY GUIDE

Appendix B—NIST SP 800-53 and NIST Cybersecurity Framework Security Controls
Related to Container Technologies

The security controls from NIST SP 800-53 Revision 4 [29] that are most important for container
technologies are listed in Table 2.
Table 2: Security Controls from NIST SP 800-53 for Container Technology Security
NIST SP 800-53 Control

Related Controls

References

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

AC-2, Account
Management

AC-3, AC-4, AC-5, AC-6, AC-10, AC-17, AC-19, AC-20,
AU-9, IA-2, IA-4, IA-5, IA-8, CM-5, CM-6, CM-11, MA-3,
MA-4, MA-5, PL-4, SC-13

AC-3, Access Enforcement

AC-2, AC-4, AC-5, AC-6, AC-16, AC-17, AC-18, AC-19,
AC-20, AC-21, AC- 22, AU-9, CM-5, CM-6, CM-11, MA-3,
MA-4, MA-5, PE-3

AC-4, Information Flow
Enforcement

AC-3, AC-17, AC-19, AC-21, CM-6, CM-7, SA-8, SC-2,
SC-5, SC-7, SC-18

AC-6, Least Privilege

AC-2, AC-3, AC-5, CM-6, CM-7, PL-2

AC-17, Remote Access

AC-2, AC-3, AC-18, AC-19, AC-20, CA-3, CA-7, CM-8,
IA-2, IA-3, IA-8, MA-4, PE-17, PL-4, SC-10, SI-4

NIST SPs 800-46, 800-77,
800-113, 800-114, 800121

AT-3, Role-Based Security
Training

AT-2, AT-4, PL-4, PS-7, SA-3, SA-12, SA-16

C.F.R. Part 5 Subpart C
(5C.F.R.930.301); NIST
SPs 800-16, 800- 50

AU-2, Audit Events

AC-6, AC-17, AU-3, AU-12, MA-4, MP-2, MP-4, SI-4

NIST SP 800-92;
https://idmanagement.gov/

AU-5, Response to Audit
Processing Failures

AU-4, SI-12

AU-6, Audit Review,
Analysis, and Reporting

AC-2, AC-3, AC-6, AC-17, AT-3, AU-7, AU-16, CA-7, CM5, CM-10, CM-11, IA-3, IA-5, IR-5, IR-6, MA-4, MP-4, PE3, PE-6, PE-14, PE-16, RA-5, SC-7, SC-18, SC-19, SI-3,
SI-4, SI-7

AU-8, Time Stamps

AU-3, AU-12

AU-9, Protection of Audit
Information

AC-3, AC-6, MP-2, MP-4, PE-2, PE-3, PE-6

AU-12, Audit Generation

AC-3, AU-2, AU-3, AU-6, AU-7

CA-9, Internal System
Connections

AC-3, AC-4, AC-18, AC-19, AU-2, AU-12, CA- 7, CM-2,
IA-3, SC-7, SI-4

CM-2, Baseline
Configuration

CM-3, CM-6, CM-8, CM-9, SA-10, PM-5, PM-7

NIST SP 800-128

CM-3, Configuration
Change Control

CA-7, CM-2, CM-4, CM-5, CM-6, CM-9, SA-10, SI- 2, SI12

NIST SP 800-128

CM-4, Security Impact
Analysis

CA-2, CA-7, CM-3, CM-9, SA-4, SA-5, SA-10, SI-2

NIST SP 800-128

CM-5, Access Restrictions
for Change

AC-3, AC-6, PE-3

CM-6, Configuration
Settings

AC-19, CM-2, CM-3, CM-7, SI-4

OMB Memoranda 07-11,
07-18, 08-22; NIST SPs
800-70, 800-128;
https://nvd.nist.gov;
https://checklists.nist.gov;
https://www.nsa.gov

APPLICATION CONTAINER SECURITY GUIDE

NIST SP 800-53 Control

Related Controls

References

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

CM-7, Least Functionality

AC-6, CM-2, RA-5, SA-5, SC-7

DoD Instruction 8551.01

CM-9, Configuration
Management Plan

CM-2, CM-3, CM-4, CM-5, CM-8, SA-10

NIST SP 800-128

CP-2, Contingency Plan

AC-14, CP-6, CP-7, CP-8, CP-9, CP-10, IR-4, IR-8, MP2, MP-4, MP-5, PM-8, PM-11

Federal Continuity
Directive 1; NIST SP 80034

CP-9, Information System
Backup

CP-2, CP- 6, MP-4, MP-5, SC-13

NIST SP 800-34

CP-10, Information System
Recovery and
Reconstitution

CA-2, CA-6, CA-7, CP-2, CP-6, CP-7, CP-9, SC-24

Federal Continuity
Directive 1; NIST SP 80034

IA-2, Identification and
Authentication
(Organizational Users)

AC-2, AC-3, AC-14, AC-17, AC-18, IA-4, IA-5, IA-8

HSPD-12; OMB
Memoranda 04-04, 06-16,
11-11; FIPS 201; NIST
SPs 800-63, 800-73, 80076, 800-78; FICAM
Roadmap and
Implementation Guidance;
https://idmanagement.gov/

IA-4, Identifier
Management

AC-2, IA-2, IA-3, IA-5, IA-8, SC-37

FIPS 201; NIST SPs 80073, 800-76, 800-78

IA-5, Authenticator
Management

AC-2, AC-3, AC-6, CM-6, IA-2, IA-4, IA-8, PL-4, PS-5,
PS-6, SC-12, SC-13, SC-17, SC-28

OMB Memoranda 04-04,
11-11; FIPS 201; NIST
SPs 800-63, 800-73, 80076, 800-78; FICAM
Roadmap and
Implementation Guidance;
https://idmanagement.gov/

IR-1, Incident Response
Policy and Procedures

PM-9

NIST SPs 800-12, 800-61,
800-83, 800-100

IR-4, Incident Handling

AU-6, CM-6, CP-2, CP-4, IR-2, IR-3, IR-8, PE-6, SC-5,
SC-7, SI-3, SI-4, SI-7

EO 13587; NIST SP 80061

MA-2, Controlled
Maintenance

CM-3, CM-4, MA-4, MP-6, PE-16, SA-12, SI-2

MA-4, Nonlocal
Maintenance

AC- 2, AC-3, AC-6, AC-17, AU-2, AU-3, IA-2, IA-4, IA-5,
IA-8, MA-2, MA-5, MP-6, PL-2, SC-7, SC-10, SC-17

FIPS 140-2, 197, 201;
NIST SPs 800-63, 800-88;
CNSS Policy 15

PL-2, System Security
Plan

AC-2, AC-6, AC-14, AC-17, AC-20, CA-2, CA-3, CA-7,
CM-9, CP-2, IR-8, MA-4, MA-5, MP-2, MP-4, MP-5, PL-7,
PM-1, PM-7, PM-8, PM-9, PM-11, SA-5, SA-17

NIST SP 800-18

PL-4, Rules of Behavior

AC-2, AC-6, AC-8, AC-9, AC-17, AC-18, AC-19, AC-20,
AT-2, AT-3, CM-11, IA-2, IA-4, IA-5, MP-7, PS-6, PS-8,
SA-5

NIST SP 800-18

RA-2, Security
Categorization

CM-8, MP-4, RA-3, SC-7

FIPS 199; NIST SPs 80030, 800-39, 800-60

RA-3, Risk Assessment

RA-2, PM-9

OMB Memorandum 0404; NIST SPs 800-30,
800-39;
https://idmanagement.gov/

SA-10, Developer
Configuration
Management

CM-3, CM-4, CM-9, SA-12, SI-2

NIST SP 800-128

APPLICATION CONTAINER SECURITY GUIDE

NIST SP 800-53 Control

Related Controls

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

SA-11, Developer Security
Testing and Evaluation

CA-2, CM-4, SA-3, SA-4, SA-5, SI-2

SA-15, Development
Process, Standards, and
Tools

SA-3, SA-8

SA-19, Component
Authenticity

PE-3, SA-12, SI-7

SC-2, Application
Partitioning

SA-4, SA-8, SC-3

SC-4, Information in
Shared Resources

AC-3, AC-4, MP-6

References
ISO/IEC 15408; NIST SP
800-53A;
https://nvd.nist.gov;
http://cwe.mitre.org;
http://cve.mitre.org;
http://capec.mitre.org

SC-6, Resource
Availability
SC-8, Transmission
Confidentiality and
Integrity

AC-17, PE-4

FIPS 140-2, 197; NIST
SPs 800-52, 800-77, 80081, 800-113; CNSS Policy
15; NSTISSI No. 7003

SI-2, Flaw Remediation

CA-2, CA-7, CM-3, CM-5, CM-8, MA-2, IR-4, RA-5, SA10, SA-11, SI-11

NIST SPs 800-40, 800128

SI-4, Information System
Monitoring

AC-3, AC-4, AC-8, AC-17, AU-2, AU-6, AU-7, AU-9, AU12, CA-7, IR-4, PE-3, RA-5, SC-7, SC-26, SC-35, SI-3,
SI-7

NIST SPs 800-61, 800-83,
800-92, 800-137

SI-7, Software, Firmware,
and Information Integrity

SA-12, SC-8, SC-13, SI-3

NIST SPs 800-147, 800155

The list below details the NIST Cybersecurity Framework [30] subcategories that are most
important for container technology security.
•

•

•

Identify: Asset Management
o ID.AM-3: Organizational communication and data flows are mapped
o ID.AM-5: Resources (e.g., hardware, devices, data, and software) are prioritized
based on their classification, criticality, and business value
Identify: Risk Assessment
o ID.RA-1: Asset vulnerabilities are identified and documented
o ID.RA-3: Threats, both internal and external, are identified and documented
o ID.RA-4: Potential business impacts and likelihoods are identified
o ID.RA-5: Threats, vulnerabilities, likelihoods, and impacts are used to determine risk
o ID.RA-6: Risk responses are identified and prioritized
Protect: Access Control
o PR.AC-1: Identities and credentials are managed for authorized devices and users
o PR.AC-2: Physical access to assets is managed and protected
o PR.AC-3: Remote access is managed
o PR.AC-4: Access permissions are managed, incorporating the principles of least
privilege and separation of duties

•

•

•
This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

•

•

•
•

•
•
•

APPLICATION CONTAINER SECURITY GUIDE

Protect: Awareness and Training
o PR.AT-2: Privileged users understand roles & responsibilities
o PR.AT-5: Physical and information security personnel understand roles &
responsibilities
Protect: Data Security
o PR.DS-2: Data-in-transit is protected
o PR.DS-4: Adequate capacity to ensure availability is maintained
o PR.DS-5: Protections against data leaks are implemented
o PR.DS-6: Integrity checking mechanisms are used to verify software, firmware, and
information integrity
Protect: Information Protection Processes and Procedures
o PR.IP-1: A baseline configuration of information technology/industrial control
systems is created and maintained
o PR.IP-3: Configuration change control processes are in place
o PR.IP-6: Data is destroyed according to policy
o PR.IP-9: Response plans (Incident Response and Business Continuity) and recovery
plans (Incident Recovery and Disaster Recovery) are in place and managed
o PR.IP-12: A vulnerability management plan is developed and implemented
Protect: Maintenance
o PR.MA-1: Maintenance and repair of organizational assets is performed and logged
in a timely manner, with approved and controlled tools
o PR.MA-2: Remote maintenance of organizational assets is approved, logged, and
performed in a manner that prevents unauthorized access
Protect: Protective Technology
o PR.PT-1: Audit/log records are determined, documented, implemented, and reviewed
in accordance with policy
o PR.PT-3: Access to systems and assets is controlled, incorporating the principle of
least functionality
Detect: Anomalies and Events
o DE.AE-2: Detected events are analyzed to understand attack targets and methods
Detect: Security Continuous Monitoring
o DE.CM-1: The network is monitored to detect potential cybersecurity events
o DE.CM-7: Monitoring for unauthorized personnel, connections, devices, and software
is performed
Respond: Response Planning
o RS.RP-1: Response plan is executed during or after an event
Respond: Analysis
o RS.AN-1: Notifications from detection systems are investigated
o RS.AN-3: Forensics are performed
Respond: Mitigation
o RS.MI-1: Incidents are contained
o RS.MI-2: Incidents are mitigated
o RS.MI-3: Newly identified vulnerabilities are mitigated or documented as accepted
risks

•

APPLICATION CONTAINER SECURITY GUIDE

Recover: Recovery Planning
o RC.RP-1: Recovery plan is executed during or after an event

Table 3 lists the security controls from NIST SP 800-53 Revision 4 [29] that can be
accomplished partially or completely by using container technologies. The rightmost column
lists the sections of this document that map to each NIST SP 800-53 control.
Table 3: NIST SP 800-53 Controls Supported by Container Technologies
NIST SP 800-53
Control

Container Technology Relevancy

Related Sections of
This Document

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

CM-3, Configuration
Change Control

Images can be used to help manage change control for apps.

2.1, 2.2, 2.3, 2.4, 4.1

SC-2, Application
Partitioning

Separating user functionality from administrator functionality can
be accomplished in part by using containers or other virtualization
technologies so that the functionality is performed in different
containers.

2 (introduction), 2.3,
4.5.2

SC-3, Security
Function Isolation

Separating security functions from non-security functions can be
accomplished in part by using containers or other virtualization
technologies so that the functions are performed in different
containers.

2 (introduction), 2.3,
4.5.2

SC-4, Information in
Shared Resources

Container technologies are designed to restrict each container’s
access to shared resources so that information cannot
inadvertently be leaked from one container to another.

2 (introduction), 2.2,
2.3, 4.4

SC-6, Resource
Availability

The maximum resources available for each container can be
specified, thus protecting the availability of resources by not
allowing any container to consume excessive resources.

2.2, 2.3

SC-7, Boundary
Protection

Boundaries can be established and enforced between containers
to restrict their communications with each other.

2 (introduction), 2.2,
2.3, 4.4

SC-39, Process
Isolation

Multiple containers can run processes simultaneously on the
same host, but those processes are isolated from each other.

2 (introduction), 2.1,
2.2, 2.3, 4.4

SI-7, Software,
Firmware, and
Information Integrity

Unauthorized changes to the contents of images can easily be
detected and the altered image replaced with a known good copy.

2.3, 4.1, 4.2

SI-14, NonPersistence

Images running within containers are replaced as needed with
new image versions, so data, files, executables, and other
information stored within running images is not persistent.

2.1, 2.3, 4.1

Similar to Table 3, Table 4 lists the NIST Cybersecurity Framework [30] subcategories that can
be accomplished partially or completely by using container technologies. The rightmost column
lists the sections of this document that map to each Cybersecurity Framework subcategory.
Table 4: NIST Cybersecurity Framework Subcategories Supported by Container Technologies
Cybersecurity Framework
Subcategory

Container Technology Relevancy

PR.DS-4: Adequate capacity to ensure
availability is maintained

The maximum resources available for each
container can be specified, thus protecting the
availability of resources by not allowing any
container to consume excessive resources.

Related Sections
of This Document
2.2, 2.3

Cybersecurity Framework
Subcategory

APPLICATION CONTAINER SECURITY GUIDE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Container Technology Relevancy

Related Sections
of This Document

PR.DS-5: Protections against data
leaks are implemented

Container technologies are designed to restrict
each container’s access to shared resources so
that information cannot inadvertently be leaked
from one container to another.

2 (introduction), 2.2,
2.3, 4.4

PR.DS-6: Integrity checking
mechanisms are used to verify
software, firmware, and information
integrity

Unauthorized changes to the contents of images
can easily be detected and the altered image
replaced with a known good copy.

2.3, 4.1, 4.2

PR.DS-7: The development and testing
environment(s) are separate from the
production environment

Using containers makes it easier to have
separate development, testing, and production
environments because the same image can be
used in all environments without adjustments.

2.1, 2.3

PR.IP-3: Configuration change control
processes are in place

Images can be used to help manage change
control for apps.

2.1, 2.2, 2.3, 2.4, 4.1

Information on these controls and guidelines on possible implementations can be found in the
following NIST publications:
•
•
•
•
•
•
•
•
•
•
•
•
•
•

FIPS 140-2, Security Requirements for Cryptographic Modules
FIPS 197, Advanced Encryption Standard (AES)
FIPS 199, Standards for Security Categorization of Federal Information and Information
Systems
FIPS 201-2, Personal Identity Verification (PIV) of Federal Employees and Contractors
SP 800-12 Rev. 1, An Introduction to Information Security
Draft SP 800-16 Rev. 1, A Role-Based Model for Federal Information
Technology/Cybersecurity Training
SP 800-18 Rev. 1, Guide for Developing Security Plans for Federal Information Systems
SP 800-30 Rev. 1, Guide for Conducting Risk Assessments
SP 800-34 Rev. 1, Contingency Planning Guide for Federal Information Systems
SP 800-39, Managing Information Security Risk: Organization, Mission, and Information
System View
SP 800-40 Rev. 3, Guide to Enterprise Patch Management Technologies
SP 800-46 Rev. 2, Guide to Enterprise Telework, Remote Access, and Bring Your Own
Device (BYOD) Security
SP 800-50, Building an Information Technology Security Awareness and Training
Program
SP 800-52 Rev. 1, Guidelines for the Selection, Configuration, and Use of Transport
Layer Security (TLS) Implementations

•
•
•

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

•
•
•
•
•
•
•
•
•
•
•
•
•
•
•
•
•
•
•

APPLICATION CONTAINER SECURITY GUIDE

SP 800-53 Rev. 4, Security and Privacy Controls for Federal Information Systems and
Organizations
SP 800-53A Rev. 4, Assessing Security and Privacy Controls in Federal Information
Systems and Organizations: Building Effective Assessment Plans
SP 800-60 Rev. 1 Vol. 1, Guide for Mapping Types of Information and Information
Systems to Security Categories
SP 800-61 Rev. 2, Computer Security Incident Handling Guide
SP 800-63 Rev. 3, Digital Identity Guidelines
SP 800-70 Rev. 3, National Checklist Program for IT Products: Guidelines for Checklist
Users and Developers
SP 800-73-4, Interfaces for Personal Identity Verification
SP 800-76-2, Biometric Specifications for Personal Identity Verification
SP 800-77, Guide to IPsec VPNs
SP 800-78-4, Cryptographic Algorithms and Key Sizes for Personal Identification
Verification (PIV)
SP 800-81-2, Secure Domain Name System (DNS) Deployment Guide
SP 800-83 Rev. 1, Guide to Malware Incident Prevention and Handling for Desktops and
Laptops
SP 800-88 Rev. 1, Guidelines for Media Sanitization
SP 800-92, Guide to Computer Security Log Management
SP 800-100, Information Security Handbook: A Guide for Managers
SP 800-113, Guide to SSL VPNs
SP 800-114 Rev. 1, User's Guide to Telework and Bring Your Own Device (BYOD)
Security
SP 800-121 Rev. 2, Guide to Bluetooth Security
SP 800-128, Guide for Security-Focused Configuration Management of Information
Systems
SP 800-137, Information Security Continuous Monitoring (ISCM) for Federal
Information Systems and Organizations
SP 800-147, BIOS Protection Guidelines
Draft SP 800-155, BIOS Integrity Measurement Guidelines

APPLICATION CONTAINER SECURITY GUIDE

Appendix C—Acronyms and Abbreviations

Selected acronyms and abbreviations used in this paper are defined below.

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

AES

Advanced Encryption Standard

API

Application Programming Interface

AUFS

Advanced Multi-Layered Unification Filesystem

BIOS

Basic Input/Output System

BYOD

Bring Your Own Device

cgroup

Control Group

CIS

Center for Internet Security

CMVP

Cryptographic Module Validation Program

CVE

Common Vulnerabilities and Exposures

CVSS

Common Vulnerability Scoring System

DevOps

Development and Operations

DNS

Domain Name System

FIPS

Federal Information Processing Standards

FIRST

Forum for Incident Response and Security Teams

FISMA

Federal Information Security Modernization Act

FOIA

Freedom of Information Act

GB

Gigabyte

I/O

Input/Output

IP

Internet Protocol

IPS

Intrusion Prevention System

IT

Information Technology

ITL

Information Technology Laboratory

LXC

Linux Container

MAC

Mandatory Access Control

NIST

National Institute of Standards and Technology

NTFS

NT File System

OMB

Office of Management and Budget

OS

Operating System

PIV

Personal Identity Verification

APPLICATION CONTAINER SECURITY GUIDE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

RTM

Root of Trust for Measurement

SDN

Software-Defined Networking

seccomp

Secure Computing

SIEM

Security Information and Event Management

SP

Special Publication

SQL

Structured Query Language

SSH

Secure Shell

SSL

Secure Sockets Layer

TLS

Transport Layer Security

TPM

Trusted Platform Module

URI

Uniform Resource Identifier

US

United States

USCIS

United States Citizenship and Immigration Services

VM

Virtual Machine

VPN

Virtual Private Network

WAF

Web Application Firewall

APPLICATION CONTAINER SECURITY GUIDE

Appendix D—Glossary

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Application
virtualization

A form of virtualization that exposes a single shared operating system
kernel to multiple discrete application instances, each of which is kept
isolated from all others on the host.

Base layer

The underlying layer of an image upon which all other components are
added.

Container

A method for packaging and securely running an application within an
application virtualization environment. Also known as an application
container or a server application container.

Container runtime

The environment for each container; comprised of binaries coordinating
multiple operating system components that isolate resources and resource
usage for running containers.

Container-specific A minimalistic host operating system explicitly designed to only run
operating system
containers.
Filesystem
virtualization

A form of virtualization that allows multiple containers to share the same
physical storage without the ability to access or alter the storage of other
containers.

General-purpose
operating system

A host operating system that can be used to run many kinds of
applications, not just applications in containers.

Host operating
system

The operating system kernel shared by multiple applications within an
application virtualization architecture.

Image

A package that contains all the files required to run a container.

Isolation

The ability to keep multiple instances of software separated so that each
instance only sees and can affect itself.

Microservice

A set of containers that work together to compose an application.

Namespace
isolation

A form of isolation that limits which resources a container may interact
with.

Operating system
virtualization

A virtual implementation of the operating system interface that can be
used to run applications written for the same operating system. [from [1]]

APPLICATION CONTAINER SECURITY GUIDE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

Orchestrator

A tool that enables DevOps personas or automation working on their
behalf to pull images from registries, deploy those images into containers,
and manage the running containers. Orchestrators are also responsible for
monitoring container resource consumption, job execution, and machine
health across hosts.

Overlay network

A software-defined networking component included in most orchestrators
that can be used to isolate communication between applications that share
the same physical network.

Registry

A service that allows developers to easily store images as they are created,
tag and catalog images for identification and version control to aid in
discovery and reuse, and find and download images that others have
created.

Resource
allocation

A mechanism for limiting how much of a host’s resources a given
container can consume.

Virtual machine

A simulated environment created by virtualization. [from [1]]

Virtualization

The simulation of the software and/or hardware upon which other
software runs. [from [1]]

APPLICATION CONTAINER SECURITY GUIDE

Appendix E—References

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

[1]

NIST Special Publication (SP) 800-125, Guide to Security for Full Virtualization
Technologies, National Institute of Standards and Technology, Gaithersburg,
Maryland, January 2011, 35pp. https://doi.org/10.6028/NIST.SP.800-125.

[2]

Docker, https://www.docker.com/

[3]

rkt, https://coreos.com/rkt/

[4]

CoreOS Container Linux, https://coreos.com/os/docs/latest

[5]

Project Atomic, http://www.projectatomic.io

[6]

Google Container-Optimized OS, https://cloud.google.com/container-optimizedos/docs/

[7]

Open Container Initiative Daemon (OCID), https://github.com/kubernetesincubator/cri-o

[8]

Jenkins, https://jenkins.io

[9]

TeamCity, https://www.jetbrains.com/teamcity/

[10]

Amazon EC2 Container Registry (ECR), https://aws.amazon.com/ecr/

[11]

Docker Hub, https://hub.docker.com/

[12]

Docker Trusted Registry, https://hub.docker.com/r/docker/dtr/

[13]

Quay Container Registry, https://quay.io

[14]

Kubernetes, https://kubernetes.io/

[15]

Apache Mesos, http://mesos.apache.org/

[16]

Docker Swarm, https://github.com/docker/swarm

[17]

NIST Special Publication (SP) 800-154, Guide to Data-Centric System Threat
Modeling (Draft), National Institute of Standards and Technology, Gaithersburg,
Maryland, March 2016, 25pp. https://csrc.nist.gov/publications/detail/sp/800154/draft.

[18]

Common Vulnerability Scoring System v3.0: Specification Document, Forum for
Incident Response and Security Teams (FIRST).
https://www.first.org/cvss/specification-document.

APPLICATION CONTAINER SECURITY GUIDE

This publication is available free of charge from: https://doi.org/10.6028/NIST.SP.800-190

[19]

NIST Special Publication (SP) 800-111, Guide to Storage Encryption Technologies
for End User Devices, National Institute of Standards and Technology, Gaithersburg,
Maryland, November 2007, 40pp. https://doi.org/10.6028/NIST.SP.800-111.

[20]

CIS Docker Benchmark, Center for Internet Security (CIS).
https://www.cisecurity.org/benchmark/docker/.

[21]

Security Enhanced Linux (SELinux), https://selinuxproject.org/page/Main_Page

[22]

AppArmor, http://wiki.apparmor.net/index.php/Main_Page

[23]

NIST Special Publication (SP) 800-123, Guide to General Server Security, National
Institute of Standards and Technology, Gaithersburg, Maryland, July 2008, 53pp.
https://doi.org/10.6028/NIST.SP.800-123

[24]

NIST Special Publication (SP) 800-164, Guidelines on Hardware-Rooted Security in
Mobile Devices (Draft), National Institute of Standards and Technology,
Gaithersburg, Maryland, October 2012, 33pp.
https://csrc.nist.gov/publications/detail/sp/800-164/draft.

[25]

NIST Special Publication (SP) 800-147, BIOS Protection Guidelines, National
Institute of Standards and Technology, Gaithersburg, Maryland, April 2011, 26pp.
https://doi.org/10.6028/NIST.SP.800-147.

[26]

NIST Special Publication (SP) 800-155, BIOS Integrity Measurement Guidelines
(Draft), National Institute of Standards and Technology, Gaithersburg, Maryland,
December 2011, 47pp. https://csrc.nist.gov/publications/detail/sp/800-155/draft.

[27]

NIST Internal Report (IR) 7904, Trusted Geolocation in the Cloud: Proof of Concept
Implementation, National Institute of Standards and Technology, Gaithersburg,
Maryland, December 2015, 59 pp. https://doi.org/10.6028/NIST.IR.7904.

[28]

NIST Special Publication (SP) 800-61 Revision 2, Computer Security Incident
Handling Guide, National Institute of Standards and Technology, Gaithersburg,
Maryland, August 2012, 79 pp. https://doi.org/10.6028/NIST.SP.800-61r2.

[29]

NIST Special Publication (SP) 800-53 Revision 4, Security and Privacy Controls for
Federal Information Systems and Organizations, National Institute of Standards and
Technology, Gaithersburg, Maryland, April 2013 (including updates as of January
15, 2014), 460pp. https://doi.org/10.6028/NIST.SP.800-53r4.

[30]

Framework for Improving Critical Infrastructure Cybersecurity Version 1.0,
National Institute of Standards and Technology, Gaithersburg, Maryland, February
12, 2014. https://www.nist.gov/document-3766.

---

<!-- source: https://tailscale.com/blog/how-nat-traversal-works -->

<div class="section pt-20 md:pt-[110px]">

<div class="container-new justify-start gap-8 lg:flex">

<div class="lg:w-max lg:max-w-3xl">

<div class="md:px-8">

<div class="flex items-center text-gray-500">

<a href="/blog" class="t-18 flex items-center gap-[5px] transition-colors duration-200 hover:text-gray-1000" type="button" aria-label="Go back" data-track="Link Clicked" data-track-properties="{&quot;label&quot;: &quot;Go Back&quot;}"><span>Blog</span></a><span class="mx-3">\|</span><span class="ml-3">August 21, 2020</span>

</div>

# How NAT traversal works

</div>

<div class="mb-4 flex flex-col gap-6 border-gray-300 md:flex-row md:p-8 lg:hidden">

<div class="flex flex-1 flex-grow flex-col items-start gap-2 px-3">

Author

<div class="flex items-center gap-1 text-sm font-normal leading-[0.875rem] tracking-[-0.018rem]">

<img src="https://cdn.sanity.io/images/w77i7m8x/production/c1d565287da262060d5300fef5cbce3953d78617-1200x1197.jpg?w=3840&amp;q=75&amp;fit=clip&amp;auto=format" class="h-8 w-8 text-xs border-white rounded-full border-[1.5px] object-cover" style="color:transparent;background-size:cover;background-position:50% 50%;background-repeat:no-repeat;background-image:url(&quot;data:image/svg+xml;charset=utf-8,%3Csvg xmlns=&#39;http://www.w3.org/2000/svg&#39; viewBox=&#39;0 0 1200 1197&#39;%3E%3Cfilter id=&#39;b&#39; color-interpolation-filters=&#39;sRGB&#39;%3E%3CfeGaussianBlur stdDeviation=&#39;20&#39;/%3E%3CfeColorMatrix values=&#39;1 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0 0 0 100 -1&#39; result=&#39;s&#39;/%3E%3CfeFlood x=&#39;0&#39; y=&#39;0&#39; width=&#39;100%25&#39; height=&#39;100%25&#39;/%3E%3CfeComposite operator=&#39;out&#39; in=&#39;s&#39;/%3E%3CfeComposite in2=&#39;SourceGraphic&#39;/%3E%3CfeGaussianBlur stdDeviation=&#39;20&#39;/%3E%3C/filter%3E%3Cimage width=&#39;100%25&#39; height=&#39;100%25&#39; x=&#39;0&#39; y=&#39;0&#39; preserveAspectRatio=&#39;none&#39; style=&#39;filter: url(%23b);&#39; href=&#39;data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/wcAAwAB/ucNC4UAAAAASUVORK5CYII=&#39;/%3E%3C/svg%3E&quot;)" loading="lazy" decoding="async" data-nimg="1" srcset="https://cdn.sanity.io/images/w77i7m8x/production/c1d565287da262060d5300fef5cbce3953d78617-1200x1197.jpg?w=1200&amp;q=75&amp;fit=clip&amp;auto=format 1x, https://cdn.sanity.io/images/w77i7m8x/production/c1d565287da262060d5300fef5cbce3953d78617-1200x1197.jpg?w=3840&amp;q=75&amp;fit=clip&amp;auto=format 2x" width="1200" height="1197" alt="David Anderson" />David Anderson

</div>

</div>

</div>

<img src="https://cdn.sanity.io/images/w77i7m8x/production/d68a410014ac19616bfa08f1faf458dd5e919dbf-600x315.svg?w=1200&amp;q=75&amp;fit=clip&amp;auto=format" class="mb-6 w-full rounded-2xl md:mb-12" style="color:transparent;background-size:cover;background-position:50% 50%;background-repeat:no-repeat;background-image:url(&quot;data:image/svg+xml;charset=utf-8,%3Csvg xmlns=&#39;http://www.w3.org/2000/svg&#39; viewBox=&#39;0 0 600 315&#39;%3E%3Cfilter id=&#39;b&#39; color-interpolation-filters=&#39;sRGB&#39;%3E%3CfeGaussianBlur stdDeviation=&#39;20&#39;/%3E%3CfeColorMatrix values=&#39;1 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0 0 0 100 -1&#39; result=&#39;s&#39;/%3E%3CfeFlood x=&#39;0&#39; y=&#39;0&#39; width=&#39;100%25&#39; height=&#39;100%25&#39;/%3E%3CfeComposite operator=&#39;out&#39; in=&#39;s&#39;/%3E%3CfeComposite in2=&#39;SourceGraphic&#39;/%3E%3CfeGaussianBlur stdDeviation=&#39;20&#39;/%3E%3C/filter%3E%3Cimage width=&#39;100%25&#39; height=&#39;100%25&#39; x=&#39;0&#39; y=&#39;0&#39; preserveAspectRatio=&#39;none&#39; style=&#39;filter: url(%23b);&#39; href=&#39;data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/wcAAwAB/ucNC4UAAAAASUVORK5CYII=&#39;/%3E%3C/svg%3E&quot;)" loading="lazy" decoding="async" data-nimg="1" srcset="https://cdn.sanity.io/images/w77i7m8x/production/d68a410014ac19616bfa08f1faf458dd5e919dbf-600x315.svg?w=640&amp;q=75&amp;fit=clip&amp;auto=format 1x, https://cdn.sanity.io/images/w77i7m8x/production/d68a410014ac19616bfa08f1faf458dd5e919dbf-600x315.svg?w=1200&amp;q=75&amp;fit=clip&amp;auto=format 2x" width="600" height="315" alt="Branded artwork in greyscale" />

<div>

<div class="Markdown-new blog-content-prose overflow-hidden">

We covered a lot of ground in our post about [*How Tailscale Works*](/blog/how-tailscale-works). However, we glossed over how we can get through NATs (Network Address Translators) and connect your devices directly to each other, no matter what’s standing between them. Let’s talk about that now!

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/50eafc1638d93b9637dcee0d55967a8fa09e05c7-1700x800.png" alt="NAT traversal with laptops diagram." />
</figure>

Let’s start with a simple problem: establishing a peer-to-peer connection between two machines. In Tailscale’s case, we want to set up a WireGuard® tunnel, but that doesn’t really matter. The techniques we use are widely applicable and the work of many people over decades. For example, <a href="https://webrtc.org/" target="_blank" rel="noreferer noopener">WebRTC</a> uses this bag of tricks to send peer-to-peer audio, video and data between web browsers. VoIP phones and some video games use similar techniques, though not always successfully.

We’ll be discussing these techniques generically, using Tailscale and others for examples where appropriate. Let’s say you’re making your own protocol and that you want NAT traversal. You need two things.

First, the protocol should be based on UDP. You *can* do NAT traversal with TCP, but it adds another layer of complexity to an already quite complex problem, and may even require kernel customizations depending on how deep you want to go. We’re going to focus on UDP for the rest of this article.

If you’re reaching for TCP because you want a stream-oriented connection when the NAT traversal is done, consider using QUIC instead. It builds on top of UDP, so we can focus on UDP for NAT traversal and still have a nice stream protocol at the end.

Second, you need direct control over the network socket that’s sending and receiving network packets. As a rule, you can’t take an existing network library and make it traverse NATs, because you have to send and receive extra packets that aren’t part of the “main” protocol you’re trying to speak. Some protocols tightly integrate the NAT traversal with the rest (e.g. WebRTC). But if you’re building your own, it’s helpful to think of NAT traversal as a separate entity that shares a socket with your main protocol. Both run in parallel, one enabling the other.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/5bef4a143b33f1a5b2ce49e919dccb4e59b7569a-1600x760.png" alt="NAT traversal with app diagram." />
</figure>

Direct socket access may be tough depending on your situation. One workaround is to run a local proxy. Your protocol speaks to this proxy, and the proxy does both NAT traversal and relaying of your packets to the peer. This layer of indirection lets you benefit from NAT traversal without altering your original program.

With prerequisites out of the way, let’s go through NAT traversal from first principles. Our goal is to get UDP packets flowing bidirectionally between two devices, so that our other protocol (WireGuard, QUIC, WebRTC, …) can do something cool. There are two obstacles to having this Just Work: stateful firewalls and NAT devices.

### Figuring out firewalls

Stateful firewalls are the simpler of our two problems. In fact, most NAT devices include a stateful firewall, so we need to solve this subset before we can tackle NATs.

There are many incarnations to consider. Some you might recognize are the Windows Defender firewall, Ubuntu’s ufw (using iptables/nftables), BSD’s pf (also used by macOS) and AWS’s Security Groups. They’re all very configurable, but the most common configuration allows all “outbound” connections and blocks all “inbound” connections. There might be a few handpicked exceptions, such as allowing inbound SSH.

But connections and “direction” are a figment of the protocol designer’s imagination. On the wire, every connection ends up being bidirectional; it’s all individual packets flying back and forth. How does the firewall know what’s inbound and what’s outbound?

That’s where the stateful part comes in. Stateful firewalls remember what packets they’ve seen in the past and can use that knowledge when deciding what to do with new packets that show up.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/2b44043b374217d6fa2d3a138b77c171df05bdf2-1600x740.png" alt="NAT traversal diagram." />
</figure>

For UDP, the rule is very simple: the firewall allows an inbound UDP packet if it previously saw a matching outbound packet. For example, if our laptop firewall sees a UDP packet leaving the laptop from `2.2.2.2:1234` to `5.5.5.5:5678`, it’ll make a note that incoming packets from `5.5.5.5:5678` to `2.2.2.2:1234` are also fine. The trusted side of the world clearly intended to communicate with `5.5.5.5:5678`, so we should let them talk back.

(As an aside, some *very* relaxed firewalls might allow traffic from anywhere back to `2.2.2.2:1234` once `2.2.2.2:1234` has communicated with anyone. Such firewalls make our traversal job easier, but are increasingly rare.)

#### Firewall face-off

This rule for UDP traffic is only a minor problem for us, as long as all the firewalls on the path are “facing” the same way. That’s usually the case when you’re communicating with a server on the internet. Our only constraint is that the machine that’s *behind* the firewall must be the one initiating all connections. Nothing can talk to it, unless it talks first.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/e4277f239f9dbd1344451fc7d5e7da067447fd4d-2100x788.png" alt="NAT traversal diagram with firewall." />
</figure>

This is fine, but not very interesting: we’ve reinvented client/server communication, where the server makes itself easily reachable to clients. In the VPN world, this leads to a hub-and-spoke topology: the hub has no firewalls blocking access to it and the firewalled spokes connect to the hub.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/2bbe8d0fa6f3a66b71f0aec01bf831a3cc1a8a65-2210x1082.png" alt="VPN AWS diagram." />
</figure>

The problems start when two of our “clients” want to talk directly. Now the firewalls are facing each other. According to the rule we established above, this means both sides must go first, but also that neither can go first, because the other side has to go first!

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/928409c960e0b0bcd53560edf80a934b24eaec11-1740x620.png" alt="Diagram of two &#39;clients&#39; trying to talk directly but facing firewalls prevent further action." />
</figure>

How do we get around this? One way would be to require users to reconfigure one or both of the firewalls to “open a port” and allow the other machine’s traffic. This is not very user friendly. It also doesn’t scale to mesh networks like Tailscale, in which we expect the peers to be moving around the internet with some regularity. And, of course, in many cases you don’t have control over the firewalls: you can’t reconfigure the router in your favorite coffee shop, or at the airport. (At least, hopefully not!)

We need another option. One that doesn’t involve reconfiguring firewalls.

#### Finessing finicky firewalls

The trick is to carefully read the rule we established for our stateful firewalls. For UDP, the rule is: **packets must flow out before packets can flow back in.**

However, nothing says the packets must be *related* to each other beyond the IPs and ports lining up correctly. As long as *some* packet flowed outwards with the right source and destination, any packet that *looks like* a response will be allowed back in, even if the other side never received your packet!

So, to traverse these multiple stateful firewalls, we need to share some information to get underway: the peers have to know in advance the `ip:port` their counterpart is using. One approach is to statically configure each peer by hand, but this approach doesn’t scale very far. To move beyond that, we built a [coordination server](/blog/how-tailscale-works#the-control-plane-key-exchange-and-coordination) to keep the `ip:port` information synchronized in a flexible, secure manner.

Then, the peers start sending UDP packets to each other. They must expect some of these packets to get lost, so they can’t carry any precious information unless you’re prepared to retransmit them. This is generally true of UDP, but especially true here. We’re *going* to lose some packets in this process.

Our laptop and workstation are now listening on fixed ports, so that they both know exactly what `ip:port` to talk to. Let’s take a look at what happens.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/d7310815a3e9f715b549b2043f60b94b04b42b6d-1740x680.png" alt="Diagram shows packet flow blocked by facing firewalls." />
</figure>

The laptop’s first packet, from `2.2.2.2:1234` to `7.7.7.7:5678`, goes through the Windows Defender firewall and out to the internet. The corporate firewall on the other end blocks the packet, since it has no record of `7.7.7.7:5678` ever talking to `2.2.2.2:1234`. However, Windows Defender now remembers that it should expect and allow responses from `7.7.7.7:5678` to `2.2.2.2:1234`.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/9cfd8653ec918a72d6909e5603d65c2ca4b6e5c9-1740x680.png" alt="Packet flow blocked by facing firewalls as shown in diagram." />
</figure>

Next, the workstation’s first packet from `7.7.7.7:5678` to `2.2.2.2:1234` goes through the corporate firewall and across the internet. When it arrives at the laptop, Windows Defender thinks “ah, a response to that outbound request I saw”, and lets the packet through! Additionally, the corporate firewall now remembers that it should expect responses from `2.2.2.2:1234` to `7.7.7.7:5678`, and that those packets are also okay.

Encouraged by the receipt of a packet from the workstation, the laptop sends another packet back. It goes through the Windows Defender firewall, through the corporate firewall (because it’s a “response” to a previously sent packet), and arrives at the workstation.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/7189e9a0b2caf65998dc2e50e84e8f4a35e73bbb-1740x680.png" alt="NAT traversal packet exchange." />
</figure>

Success! We’ve established two-way communication through a pair of firewalls that, at first glance, would have prevented it.

#### Creative connectivity caveats

It’s not always so easy. We’re relying on some indirect influence over third-party systems, which requires careful handling. What do we need to keep in mind when managing firewall-traversing connections?

Both endpoints must attempt communication at roughly the same time, so that all the intermediate firewalls open up while both peers are still around. One approach is to have the peers retry continuously, but this is wasteful. Wouldn’t it be better if both peers knew to start establishing a connection at the same time?

This may sound a little recursive: to communicate, first you need to be able to communicate. However, this preexisting “side channel” doesn’t need to be very fancy: it can have a few seconds of latency, and only needs to deliver a few thousand bytes in total, so a tiny VM can easily be a matchmaker for thousands of machines.

In the distant past, I used XMPP chat messages as the side channel, with great results. As another example, WebRTC requires you to come up with your own “signalling channel” (a name that reveals WebRTC’s IP telephony ancestry), and plug it into the WebRTC APIs. In Tailscale, our coordination server and fleet of DERP (Detour Encrypted Routing Protocol) servers act as our side channel.

Stateful firewalls have limited memory, meaning that we need periodic communication to keep connections alive. If no packets are seen for a while (a common value for UDP is 30 seconds), the firewall forgets about the session, and we have to start over. To avoid this, we use a timer and must either send packets regularly to reset the timers, or have some out-of-band way of restarting the connection on demand.

On the plus side, one thing we *don’t* need to worry about is exactly how many firewalls exist between our two peers. As long as they are stateful and allow outbound connections, the simultaneous transmission technique will get through any number of layers. That’s really nice, because it means we get to implement the logic once, and it’ll work everywhere.

…Right?

Well, not quite. For this to work, our peers need to know in advance what `ip:port` to use for their counterparts. This is where NATs come into play, and ruin our fun.

### The nature of NATs

We can think of NAT (Network Address Translator) devices as stateful firewalls with one more really annoying feature: in addition to all the stateful firewalling stuff, they also alter packets as they go through.

A NAT device is anything that does any kind of Network Address Translation, i.e. altering the source or destination IP address or port. However, when talking about connectivity problems and NAT traversal, all the problems come from Source NAT, or SNAT for short. As you might expect, there is also DNAT (Destination NAT), and it’s very useful but not relevant to NAT traversal.

The most common use of SNAT is to connect many devices to the internet, using fewer IP addresses than the number of devices. In the case of consumer-grade routers, we map all devices onto a single public-facing IP address. This is desirable because it turns out that there are way more devices in the world that want internet access, than IP addresses to give them (at least in IPv4 — we’ll come to IPv6 in a little bit). NATs let us have many devices sharing a single IP address, so despite the global shortage of IPv4 addresses, we can scale the internet further with the addresses at hand.

#### Navigating a NATty network

Let’s look at what happens when your laptop is connected to your home Wi-Fi and talks to a server on the internet.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/6eb196d17f6a5fc312a5ed657f6f5a2a47213cf3-2000x760.png" alt="Diagram shows established two-way communication through a pair of firewalls." />
</figure>

Your laptop sends UDP packets from `192.168.0.20:1234` to `7.7.7.7:5678`. This is exactly the same as if the laptop had a public IP. But that won’t work on the internet: `192.168.0.20` is a private IP address, which appears on many different peoples’ private networks. The internet won’t know how to get responses back to us.

Enter the home router. The laptop’s packets flow through the home router on their way to the internet, and the router sees that this is a new session that it’s never seen before.

It knows that `192.168.0.20` won’t fly on the internet, but it can work around that: it picks some unused UDP port on its own public IP address — we’ll use `2.2.2.2:4242` — and creates a *NAT mapping* that establishes an equivalence: `192.168.0.20:1234` on the LAN side is the same as `2.2.2.2:4242` on the internet side.

From now on, whenever it sees packets that match that mapping, it will rewrite the IPs and ports in the packet appropriately.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/953404277d143f8e1ece8df72697208593faccb0-2080x640.png" alt="Diagram shows laptop connected to home Wi-Fi, talking to a server on the internet." />
</figure>

Resuming our packet’s journey: the home router applies the NAT mapping it just created, and sends the packet onwards to the internet. Only now, the packet is from `2.2.2.2:4242`, not `192.168.0.20:1234`. It goes on to the server, which is none the wiser. It’s communicating with `2.2.2.2:4242`, like in our previous examples sans NAT.

Responses from the server flow back the other way as you’d expect, with the home router rewriting `2.2.2.2:4242` back to `192.168.0.20:1234`. The laptop is *also* none the wiser, from its perspective the internet magically figured out what to do with its private IP address.

Our example here was with a home router, but the same principle applies on corporate networks. The usual difference there is that the NAT layer consists of multiple machines (for high availability or capacity reasons), and they can have more than one public IP address, so that they have more public `ip:port` combinations to choose from and can sustain more active clients at once.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/cdd34c97cc748ad3a478656650dc5c3f6091dc12-2300x1076.png" alt="Multiple NATs on a single layer allow for higher availability or capacity, but function the same as a single NAT." />
<figcaption aria-hidden="true"><p>Multiple NATs on a single layer allow for higher availability or capacity, but function the same as a single NAT.</p></figcaption>
</figure>

#### A study in STUN

We now have a problem that looks like our earlier scenario with the stateful firewalls, but with NAT devices:

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/20d2f883c81f9771bc15fcde173334b46f7beabb-2180x620.png" alt="Diagram shows laptop’s packets flowing through the home router on their way to the internet." />
</figure>

Our problem is that our two peers don’t know what the `ip:port` of their peer is. Worse, strictly speaking there is *no* `ip:port` until the other peer sends packets, since NAT mappings only get created when outbound traffic towards the internet requires it. We’re back to our stateful firewall problem, only worse: both sides have to speak first, but neither side knows to whom to speak, and can’t know until the other side speaks first.

How do we break the deadlock? That’s where STUN comes in. STUN is both a set of studies of the detailed behavior of NAT devices, and a protocol that aids in NAT traversal. The main thing we care about for now is the network protocol.

STUN relies on a simple observation: when you talk to a server on the internet from a NATed client, the server sees the public `ip:port` that your NAT device created for you, not your LAN `ip:port`. So, the server can *tell* you what `ip:port` it saw. That way, you know what traffic from your LAN `ip:port` looks like on the internet, you can tell your peers about that mapping, and now they know where to send packets! We’re back to our “simple” case of firewall traversal.

That’s fundamentally all that the STUN protocol is: your machine sends a “what’s my endpoint from your point of view?” request to a STUN server, and the server replies with “here’s the `ip:port` that I saw your UDP packet coming from.”

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/b48af5689535a521c586d6f535bac4f6a95d62b7-1840x976.png" alt="STUN is both a set of studies of the detailed behavior of NAT devices, and a protocol that aids in NAT traversal." />
</figure>

(The STUN protocol has a bunch more stuff in it — there’s a way of obfuscating the `ip:port` in the response to stop really broken NATs from mangling the packet’s payload, and a whole authentication mechanism that only really gets used by TURN and ICE, sibling protocols to STUN that we’ll talk about in a bit. We can ignore all of that stuff for address discovery.)

Incidentally, this is why we said in the introduction that, if you want to implement this yourself, the NAT traversal logic and your main protocol have to share a network socket. Each socket gets a different mapping on the NAT device, so in order to discover your public `ip:port`, you have to send and receive STUN packets from the socket that you intend to use for communication, otherwise you’ll get a useless answer.

#### How this helps

Given STUN as a tool, it seems like we’re close to done. Each machine can do STUN to discover the public-facing `ip:port` for its local socket, tell its peers what that is, everyone does the firewall traversal stuff, and we’re all set… Right?

Well, it’s a mixed bag. This’ll work in some cases, but not others. Generally speaking, this’ll work with most home routers, and will fail with some corporate NAT gateways. The probability of failure increases the more the NAT device’s brochure mentions that it’s a security device. (NATs do not enhance security in any meaningful way, but that’s a rant for another time.)

The problem is an assumption we made earlier: when the STUN server told us that we’re `2.2.2.2:4242` from its perspective, we assumed that meant that we’re `2.2.2.2:4242` from the entire internet’s perspective, and that therefore anyone can reach us by talking to `2.2.2.2:4242`.

As it turns out, that’s not always true. Some NAT devices behave exactly in line with our assumptions. Their stateful firewall component still wants to see packets flowing in the right order, but we can reliably figure out the correct `ip:port` to give to our peer and do our simultaneous transmission trick to get through. Those NATs are great, and our combination of STUN and the simultaneous packet sending will work fine with those.

(in theory, there are also NAT devices that are super relaxed, and don’t ship with stateful firewall stuff at all. In those, you don’t even need simultaneous transmission, the STUN request gives you an internet `ip:port` that anyone can connect to with no further ceremony. If such devices do still exist, they’re increasingly rare.)

Other NAT devices are more difficult, and create a completely different NAT mapping for every different destination that you talk to. On such a device, if we use the same socket to send to `5.5.5.5:1234` and `7.7.7.7:2345`, we’ll end up with two different ports on 2.2.2.2, one for each destination. If you use the wrong port to talk back, you don’t get through.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/c9edd473a0702412836a0f0efa1024b2df60a22e-2000x1076.png" alt="Example of when NAT devices are more difficult, and create a completely different NAT mapping for every different destination." />
</figure>

#### Naming our NATs

Now that we’ve discovered that not all NAT devices behave in the same way, we should talk terminology. If you’ve done anything related to NAT traversal before, you might have heard of “Full Cone”, “Restricted Cone”, “Port-Restricted Cone” and “Symmetric” NATs. These are terms that come from early research into NAT traversal.

That terminology is honestly quite confusing. I always look up what a Restricted Cone NAT is supposed to be. Empirically, I’m not alone in this, because most of the internet calls “easy” NATs Full Cone, when these days they’re much more likely to be Port-Restricted Cone.

More recent research and RFCs have come up with a much better taxonomy. First of all, they recognize that there are many more varying dimensions of behavior than the single “cone” dimension of earlier research, so focusing on the cone-ness of your NAT isn’t necessarily helpful. Second, they came up with words that more plainly convey what the NAT is doing.

The “easy” and “hard” NATs above differ in a single dimension: whether or not their NAT mappings depend on what the destination is. <a href="https://tools.ietf.org/html/rfc4787" target="_blank" rel="noreferer noopener">RFC 4787</a> calls the easy variant “Endpoint-Independent Mapping” (EIM for short), and the hard variant “Endpoint-Dependent Mapping” (EDM for short). There’s a subcategory of EDM that specifies whether the mapping varies only on the destination IP, or on both the destination IP and port. For NAT traversal, the distinction doesn’t matter. Both kinds of EDM NATs are equally bad news for us.

In the grand tradition of naming things being hard, endpoint-independent NATs still depend on an endpoint: each *source* `ip:port` gets a different mapping, because otherwise your packets would get mixed up with someone else’s packets, and that would be chaos. Strictly speaking, we should say “Destination Endpoint Independent Mapping” (DEIM?), but that’s a mouthful, and since “Source Endpoint Independent Mapping” would be another way to say “broken”, we don’t specify. Endpoint always means “Destination Endpoint.”

You might be wondering how 2 kinds of endpoint dependence maps into 4 kinds of cone-ness. The answer is that cone-ness encompasses two orthogonal dimensions of NAT behavior. One is NAT mapping behavior, which we looked at above, and the other is stateful firewall behavior. Like NAT mapping behavior, the firewalls can be Endpoint-Independent or a couple of variants of Endpoint-Dependent. If you throw all of these into a matrix, you can reconstruct the cone-ness of a NAT from its more fundamental properties:

#### NAT Cone Types

|  | **Endpoint-Independent NAT mapping** | **Endpoint-Dependent NAT mapping (all types)** |
|----|----|----|
| **Endpoint-Independent firewall** | Full Cone NAT | N/A\* |
| **Endpoint-Dependent firewall (dest. IP only)** | Restricted Cone NAT | N/A\* |
| **Endpoint-Dependent firewall (dest. IP+port)** | Port-Restricted Cone NAT | Symmetric NAT |

\* can theoretically exist, but don't show up in the wild

Once broken down like this, we can see that cone-ness isn’t terribly useful to us. The major distinction we care about is Symmetric versus anything else — in other words, we care about whether a NAT device is EIM or EDM.

While it’s neat to know exactly how your firewall behaves, we don’t care from the point of view of writing NAT traversal code. Our simultaneous transmission trick will get through all three variants of firewalls. In the wild we’re overwhelmingly dealing only with IP-and-port endpoint-dependent firewalls. So, for practical code, we can simplify the table down to:

|  | Endpoint-Independent NAT mapping | Endpoint-Dependent NAT mapping (dest. IP only) |
|----|----|----|
| **Firewall is yes** | Easy NAT | Hard NAT |

If you’d like to read more about the newer taxonomies of NATs, you can get the full details in RFCs <a href="https://tools.ietf.org/html/rfc4787" target="_blank" rel="noreferer noopener">4787</a> (NAT Behavioral Requirements for UDP), <a href="https://tools.ietf.org/html/rfc5382" target="_blank" rel="noreferer noopener">5382</a> (for TCP) and <a href="https://tools.ietf.org/html/rfc5508" target="_blank" rel="noreferer noopener">5508</a> (for ICMP). And if you’re implementing a NAT device, these RFCs are also your guide to what behaviors you *should* implement, to make them well-behaved devices that play well with others and don’t generate complaints about Halo multiplayer not working.

Back to our NAT traversal. We were doing well with STUN and firewall traversal, but these hard NATs are a big problem. It only takes one of them in the whole path to break our current traversal plans.

But wait, this post is titled “how NAT traversal works”, not “how NAT traversal doesn’t work.” So presumably, I have a trick up my sleeve to get out of this, right?

#### Have you considered giving up?

This is a good time to have the awkward part of our chat: what happens when we empty our entire bag of tricks, and we *still* can’t get through? A lot of NAT traversal code out there gives up and declares connectivity impossible. That’s obviously not acceptable for us; Tailscale is nothing without the connectivity.

We could use a relay that both sides can talk to unimpeded, and have it shuffle packets back and forth. But wait, isn’t that terrible?

Sort of. It’s certainly not as good as a direct connection, but if the relay is “near enough” to the network path your direct connection would have taken, and has enough bandwidth, the impact on your connection quality isn’t huge. There will be a bit more latency, maybe less bandwidth. That’s still much better than no connection at all, which is where we were heading.

And keep in mind that we only resort to this in cases where direct connections fail. We can still establish direct connections through a *lot* of different networks. Having relays to handle the long tail isn’t that bad.

Additionally, some networks can break our connectivity much more directly than by having a difficult NAT. For example, we’ve observed that the UC Berkeley guest Wi-Fi blocks all outbound UDP except for DNS traffic. No amount of clever NAT tricks is going to get around the firewall eating your packets. So, we need some kind of reliable fallback no matter what.

You could implement relays in a variety of ways. The classic way is a protocol called TURN (Traversal Using Relays around NAT). We’ll skip the protocol details, but the idea is that you authenticate yourself to a TURN server on the internet, and it tells you “okay, I’ve allocated `ip:port`, and will relay packets for you.” You tell your peer the TURN `ip:port`, and we’re back to a completely trivial client/server communication scenario.

For Tailscale, we didn’t use TURN for our relays. It’s not a particularly pleasant protocol to work with, and unlike STUN there’s no real interoperability benefit since there are no open TURN servers on the internet.

Instead, we created [DERP (Detoured Encrypted Routing Protocol)](/blog/how-tailscale-works#encrypted-tcp-relays-derp), which is a general purpose packet relaying protocol. It runs over HTTP, which is handy on networks with strict outbound rules, and relays encrypted payloads based on the destination’s public key.

As we briefly touched on earlier, we use this communication path both as a data relay when NAT traversal fails (in the same role as TURN in other systems) and as the side channel to help with NAT traversal. DERP is both our fallback of last resort to get connectivity, and our helper to upgrade to a peer-to-peer connection, when that’s possible.

Now that we have a relay, in addition to the traversal tricks we’ve discussed so far, we’re in pretty good shape. We can’t get through *everything* but we can get through quite a lot, and we have a backup for when we fail. If you stopped reading now and implemented just the above, I’d estimate you could get a direct connection over 90% of the time, and your relays guarantee *some* connectivity all the time.

### NAT notes for nerds

But… If you’re not satisfied with “good enough”, there’s still a lot more we can do! What follows is a somewhat miscellaneous set of tricks, which can help us out in specific situations. None of them will solve NAT traversal by itself, but by combining them judiciously, we can get incrementally closer to a 100% success rate.

#### The benefits of birthdays

Let’s revisit our problem with hard NATs. The key issue is that the side with the easy NAT doesn’t know what `ip:port` to send to on the hard side. But *must* send to the right `ip:port` in order to open up its firewall to return traffic. What can we do about that?

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/647364b5f593aafded475c9018f5a299f9893104-2000x760.png" alt="Illustration of key issue when the side with the easy NAT doesn’t know what ip:port to send to on the hard side." />
</figure>

Well, we know *some* `ip:port` for the hard side, because we ran STUN. Let’s assume that the IP address we got is correct. That’s not *necessarily* true, but let’s run with the assumption for now. As it turns out, it’s mostly safe to assume this. (If you’re curious why, see REQ-2 in <a href="https://tools.ietf.org/html/rfc4787" target="_blank" rel="noreferer noopener">RFC 4787</a>.)

If the IP address is correct, our only unknown is the port. There’s 65,535 possibilities… Could we try all of them? At 100 packets/sec, that’s a worst case of 10 minutes to find the right one. It’s better than nothing, but not great. And it *really* looks like a port scan (because in fairness, it is), which may anger network intrusion detection software.

We can do much better than that, with the help of the <a href="https://en.wikipedia.org/wiki/Birthday_problem" target="_blank" rel="noreferer noopener">birthday paradox</a>. Rather than open 1 port on the hard side and have the easy side try 65,535 possibilities, let’s open, say, 256 ports on the hard side (by having 256 sockets sending to the easy side’s `ip:port`), and have the easy side probe target ports at random.

I’ll spare you the detailed math, but you can check out the dinky <a href="https://github.com/danderson/nat-birthday-paradox" target="_blank" rel="noreferer noopener">python calculator</a> I made while working it out. The calculation is a very slight variant on the “classic” birthday paradox, because it’s looking at collisions between two sets containing distinct elements, rather than collisions within a single set. Fortunately, the difference works out slightly in our favor! Here’s the chances of a collision of open ports (i.e. successful communication), as the number of random probes from the easy side increases, and assuming 256 ports on the hard side:

| Number of random probes | Chance of success |
|-------------------------|-------------------|
| 174                     | 50%               |
| 256                     | 64%               |
| 1024                    | 98%               |
| 2048                    | 99.9%             |

If we stick with a fairly modest probing rate of 100 ports/sec, half the time we’ll get through in under 2 seconds. And even if we get unlucky, 20 seconds in we’re virtually guaranteed to have found a way in, after probing less than 4% of the total search space.

That’s great! With this additional trick, one hard NAT in the path is an annoying speedbump, but we can manage. What about two?

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/82546090404cf5ab862b7f1ed541ee13a34d2d5a-2000x760.png" alt="Diagram shows random destination ports probed through a hard NAT resulting in a random source port." />
</figure>

We can try to apply the same trick, but now the search is much harder: each random destination port we probe through a hard NAT also results in a random *source* port. That means we’re now looking for a collision on a `{source port, destination port}` pair, rather than just the destination port.

Again I’ll spare you the calculations, but after 20 seconds in the same regime as the previous setup (256 probes from one side, 2048 from the other), our chance of success is… 0.01%.

This shouldn’t be surprising if you’ve studied the birthday paradox before. The birthday paradox lets us convert `N` “effort” into something on the order of `sqrt(N)`. But we squared the size of the search space, so even the reduced amount of effort is still a lot more effort. To hit a 99.9% chance of success, we need each side to send 170,000 probes. At 100 packets/sec, that’s 28 minutes of trying before we can communicate. 50% of the time we’ll succeed after “only” 54,000 packets, but that’s still 9 minutes of waiting around with no connection. Still, that’s better than the 1.2 *years* it would take without the birthday paradox.

In some applications, 28 minutes might still be worth it. Spend half an hour brute-forcing your way through, then you can keep pinging to keep the open path alive indefinitely — or at least until one of the NATs reboots and dumps all its state, then you’re back to brute forcing. But it’s not looking good for any kind of interactive connectivity.

Worse, if you look at common office routers, you’ll find that they have a surprisingly low limit on active sessions. For example, a Juniper SRX 300 maxes out at 64,000 active sessions. We’d consume its entire session table with our one attempt to get through! And that’s assuming the router behaves gracefully when overloaded. *And* this is all to get a single connection! What if we have 20 machines doing this behind the same router? Disaster.

Still, with this trick we can make it through a slightly harder network topology than before. That’s a big deal, because home routers tend to be easy NATs, and hard NATs tend to be office routers or cloud NAT gateways. That means this trick buys us improved connectivity for the home-to-office and home-to-cloud scenarios, as well as a few office-to-cloud and cloud-to-cloud scenarios.

#### Partially manipulating port maps

Our hard NATs would be so much easier if we could ask the NATs to stop being such jerks, and let more stuff through. Turns out, there’s a protocol for that! Three of them, to be precise. Let’s talk about port mapping protocols.

The oldest is the <a href="https://openconnectivity.org/developer/specifications/upnp-resources/upnp/internet-gateway-device-igd-v-2-0/" target="_blank" rel="noreferer noopener">UPnP IGD</a> (Universal Plug’n’Play Internet Gateway Device) protocol. It was born in the late 1990’s, and as such uses a lot of very 90’s technology (XML, SOAP, multicast HTTP over UDP — yes, really) and is quite hard to implement correctly and securely — but a lot of routers shipped with UPnP, and a lot still do. If we strip away all the fluff, we find a very simple request-response that all three of our port mapping protocols implement: “Hi, please forward a WAN port to `lan-ip:port`,” and “okay, I’ve allocated `wan-ip:port` for you.”

Speaking of stripping away the fluff: some years after UPnP IGD came out, Apple launched a competing protocol called <a href="https://tools.ietf.org/html/rfc6886" target="_blank" rel="noreferer noopener">NAT-PMP</a> (NAT Port Mapping Protocol). Unlike UPnP, it *only* does port forwarding, and is extremely simple to implement, both on clients and on NAT devices. A little bit after that, NAT-PMP v2 was reborn as <a href="https://tools.ietf.org/html/rfc6887" target="_blank" rel="noreferer noopener">PCP</a> (Port Control Protocol).

So, to help our connectivity further, we can look for UPnP IGD, NAT-PMP and PCP on our local default gateway. If one of the protocols elicits a response, we request a public port mapping. You can think of this as a sort of supercharged STUN: in addition to discovering our public `ip:port`, we can instruct the NAT to be friendlier to our peers, by not enforcing firewall rules for that port. Any packet from anywhere that lands on our mapped port will make it back to us.

You can’t rely on these protocols being present. They might not be implemented on your devices. They might be disabled by default and nobody knew to turn them on. They might have been disabled by policy.

Disabling by policy is fairly common because UPnP suffered from a number of high-profile vulnerabilities (since fixed, so newer devices can safely offer UPnP, if implemented properly). Unfortunately, many devices come with a single “UPnP” checkbox that actually toggles UPnP, NAT-PMP and PCP all at once, so folks concerned about UPnP’s security end up disabling the perfectly safe alternatives as well.

Still, when it’s available, it effectively makes one NAT vanish from the data path, which usually makes connectivity trivial… But let’s look at the unusual cases.

#### Negotiating numerous NATs

So far, the topologies we’ve looked at have each client behind one NAT device, with the two NATs facing each other. What happens if we build a “double NAT”, by chaining two NATs in front of one of our machines?

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/b35c4c4e9151c88c07ef9b77daf2a1bcc97dc36b-2000x760.png" alt="What happens if we build a “double NAT”, by chaining two NATs in front of one of our machines?" />
<figcaption aria-hidden="true"><p>What happens if we build a “double NAT”, by chaining two NATs in front of one of our machines?</p></figcaption>
</figure>

In this example, not much of interest happens. Packets from client A go through two different layers of NAT on their way to the internet. But the outcome is the same as it was with multiple layers of stateful firewalls: the extra layer is invisible to everyone, and our other techniques will work fine regardless of how many layers there are. All that matters is the behavior of the “last” layer before the internet, because that’s the one that our peer has to find a way through.

The big thing that breaks is our port mapping protocols. They act upon the layer of NAT closest to the client, whereas the one we need to influence is the one furthest away. You can still use the port mapping protocols, but you’ll get an `ip:port` in the “middle” network, which your remote peer cannot reach. Unfortunately, none of the protocols give you enough information to find the “next NAT up” to repeat the process there, although you could try your luck with a traceroute and some blind requests to the next few hops.

Breaking port mapping protocols is the reason why the internet is so full of warnings about the evils of double-NAT, and how you should bend over backwards to avoid them. But in fact, double-NAT is entirely invisible to most internet-using applications, because most applications don’t try to do this kind of explicit NAT traversal.

I’m definitely not saying that you *should* set up a double-NAT in your network. Breaking the port mapping protocols will degrade multiplayer on many video games, and will likely strip IPv6 from your network, which robs you of some very good options for NAT-free connectivity. But, if circumstances beyond your control force you into a double-NAT, and you can live with the downsides, most things will still work fine.

Which is a good thing, because you know what circumstances beyond your control force you to double-NAT? Let’s talk carrier-grade NAT.

#### Concerning CGNATs

Even with NATs to stretch the supply of IPv4 addresses, we’re *still* running out, and ISPs can no longer afford to give one entire public IP address to every home on their network. To work around this, ISPs apply SNAT recursively: your home router SNATs your devices to an “intermediate” IP address, and further out in the ISP’s network a second layer of NAT devices map those intermediate IPs onto a smaller number of public IPs. This is “carrier-grade NAT”, or CGNAT for short.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/96c154b056a1c0a992e131423c81fcfb1e6df368-2100x1080.png" alt="Diagram of “carrier-grade NAT” (CGNAT)." />
</figure>

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/4fb6b92dd545e2e365cd5739e5ef4dbc9b554875-2100x1080.png" alt="How do we connect two peers who are behind the same CGNAT, but different home NATs within?" />
<figcaption aria-hidden="true"><p>How do we connect two peers who are behind the same CGNAT, but different home NATs within?</p></figcaption>
</figure>

Carrier-grade NAT is an important development for NAT traversal. Prior to CGNAT, enterprising users could work around NAT traversal difficulties by manually configuring port forwarding on their home routers. But you can’t reconfigure the ISP’s CGNAT! Now even power users have to wrestle with the problems NATs pose.

The good news: this is a run of the mill double-NAT, and so as we covered above it’s mostly okay. Some stuff won’t work as well as it could, but things work well enough that ISPs can charge money for it. Aside from the port mapping protocols, everything from our current bag of tricks works fine in a CGNAT world.

We do have to overcome a new challenge, however: how do we connect two peers who are behind the same CGNAT, but different home NATs within? That’s how we set up peers A and B in the diagram above.

The problem here is that STUN doesn’t work the way we’d like. We’d like to find out our `ip:port` on the “middle network”, because it’s effectively playing the role of a miniature internet to our two peers. But STUN tells us what our `ip:port` is from the STUN server’s point of view, and the STUN server is out on the internet, beyond the CGNAT.

If you’re thinking that port mapping protocols can help us here, you’re right! If either peer’s home NAT supports one of the port mapping protocols, we’re happy, because we have an `ip:port` that behaves like an un-NATed server, and connecting is trivial. Ironically, the fact that double NAT “breaks” the port mapping protocols helps us! Of course, we still can’t count on these protocols helping us out, doubly so because CGNAT ISPs tend to turn them off in the equipment they put in homes in order to avoid software getting confused by the “wrong” results they would get.

But what if we don’t get lucky, and can’t map ports on our NATs? Let’s go back to our STUN-based technique and see what happens. Both peers are behind the same CGNAT, so let’s say that STUN tells us that peer A is `2.2.2.2:1234`, and peer B is `2.2.2.2:5678`.

The question is: what happens when peer A sends a packet to `2.2.2.2:5678`? We might hope that the following takes place in the CGNAT box:

- Apply peer A’s NAT mapping, rewrite the packet to be from `2.2.2.2:1234` and to `2.2.2.2:5678`.

- Notice that `2.2.2.2:5678` matches peer B’s *incoming* NAT mapping, rewrite the packet to be from `2.2.2.2:1234` and to peer B’s private IP.

- Send the packet on to peer B, on the “internal” interface rather than off towards the internet.

This behavior of NATs is called hairpinning, and with all this dramatic buildup you won’t be surprised to learn that hairpinning works on some NATs and not others.

In fact, a great many otherwise well-behaved NAT devices don’t support hairpinning, because they make assumptions like “a packet from my internal network to a non-internal IP address will always flow outwards to the internet”, and so end up dropping packets as they try to turn around within the router. These assumptions might even be baked into routing silicon, where it’s impossible to fix without new hardware.

Hairpinning, or lack thereof, is a trait of all NATs, not just CGNATs. In most cases, it doesn’t matter, because you’d expect two LAN devices to talk directly to each other rather than hairpin through their default gateway. And it’s a pity that it usually doesn’t matter, because that’s probably why hairpinning is commonly broken.

But once CGNAT is involved, hairpinning becomes vital to connectivity. Hairpinning lets you apply the same tricks that you use for internet connectivity, without worrying about whether you’re behind a CGNAT. If both hairpinning and port mapping protocols fail, you’re stuck with relaying.

#### Ideally IPv6, NAT64 notwithstanding

By this point I expect some of you are shouting at your screens that the solution to all this nonsense is IPv6. All this is happening because we’re running out of IPv4 addresses, and we keep piling on NATs to work around that. A much simpler fix would be to not have an IP address shortage, and make every device in the world reachable without NATs. Which is exactly what IPv6 gets us.

And you’re right! Sort of. It’s true that in an IPv6-only world, all of this becomes much simpler. Not trivial, mind you, because we’re still stuck with stateful firewalls. Your office workstation may have a globally reachable IPv6 address, but I’ll bet there’s still a corporate firewall enforcing “outbound connections only” between you and the greater internet. And on-device firewalls are still there, enforcing the same thing.

So, we still need the firewall traversal stuff from the start of the article, and a side channel so that peers can know what `ip:port` to talk to. We’ll probably also still want fallback relays that use a well-like protocol like HTTP, to get out of networks that block outbound UDP. But we can get rid of STUN, the birthday paradox trick, port mapping protocols, and all the hairpinning bumf. That’s much nicer!

The big catch is that we currently don’t have an all-IPv6 world. We have a world that’s mostly IPv4, and <a href="https://www.google.com/intl/en/ipv6/statistics.html" target="_blank" rel="noreferer noopener">about 33% IPv6</a>. Those 34% are very unevenly distributed, so a particular set of peers could be 100% IPv6, 0% IPv6, or anywhere in between.

What this means, unfortunately, is that IPv6 isn’t *yet* the solution to our problems. For now, it’s just an extra tool in our connectivity toolbox. It’ll work fantastically well with some pairs of peers, and not at all for others. If we’re aiming for “connectivity no matter what”, we have to also do IPv4+NAT stuff.

Meanwhile, the coexistence of IPv6 and IPv4 introduces yet another new scenario we have to account for: NAT64 devices.

<figure class="image-wide">
<img src="https://cdn.sanity.io/images/w77i7m8x/production/d84e6f36bd77b3cd3b0524c7fac9a5c17fb96f05-2000x900.png" alt="Diagram shows the coexistence of IPv6 and IPv4 introducing a scenario for NAT64 devices." />
</figure>

So far, the NATs we’ve looked at have been NAT44: they translate IPv4 addresses on one side to different IPv4 addresses on the other side. NAT64, as you might guess, translates between protocols. IPv6 on the internal side of the NAT becomes IPv4 on the external side. Combined with DNS64 to translate IPv4 DNS answers into IPv6, you can present an IPv6-only network to the end device, while still giving access to the IPv4 internet.

(Incidentally, you can extend this naming scheme indefinitely. There have been some experiments with NAT46; you could deploy NAT66 if you enjoy chaos; and some RFCs use NAT444 for carrier-grade NAT.)

This works fine if you only deal in DNS names. If you connect to google.com, turning that into an IP address involves the DNS64 apparatus, which lets the NAT64 get involved without you being any the wiser.

But we care deeply about specific IPs and ports for our NAT and firewall traversal. What about us? If we’re lucky, our device supports CLAT (Customer-side translator — from Customer XLAT). CLAT makes the OS pretend that it has direct IPv4 connectivity, using NAT64 behind the scenes to make it work out. On CLAT devices, we don’t need to do anything special.

CLAT is very common on mobile devices, but very uncommon on desktops, laptops and servers. On those, we have to explicitly do the work CLAT would have done: detect the existence of a NAT64+DNS64 setup, and use it appropriately.

Detecting NAT64+DNS64 is easy: send a DNS request to `ipv4only.arpa.` That name resolves to known, constant IPv4 addresses, and only IPv4 addresses. If you get IPv6 addresses back, you know that a DNS64 did some translation to steer you to a NAT64. That lets you figure out what the NAT64 prefix is.

From there, to talk to IPv4 addresses, send IPv6 packets to `{NAT64 prefix + IPv4 address}`. Similarly, if you receive traffic from `{NAT64 prefix + IPv4 address}`, that’s IPv4 traffic. Now speak STUN through the NAT64 to discover your public `ip:port` on the NAT64, and you’re back to the classic NAT traversal problem — albeit with a bit more work.

Fortunately for us, this is a fairly esoteric corner case. Most v6-only networks today are mobile operators, and almost all phones support CLAT. ISPs running v6-only networks deploy CLAT on the router they give you, and again you end up none the wiser. But if you want to get those last few opportunities for connectivity, you’ll have to explicitly support talking to v4-only peers from a v6-only network as well.

### Integrating it all with ICE

We’re in the home stretch. We’ve covered stateful firewalls, simple and advanced NAT tricks, IPv4 and IPv6. So, implement all the above, and we’re done!

Except, how do you figure out which tricks to use for a particular peer? How do you figure out if this is a simple stateful firewall problem, or if it’s time to bust out the birthday paradox, or if you need to fiddle with NAT64 by hand? Or maybe the two of you are on the same Wi-Fi network, with no firewalls and no effort required.

Early research into NAT traversal had you precisely characterize the path between you and your peer, and deploy a specific set of workarounds to defeat that exact path. But as it turned out, network engineers and NAT box programmers have many inventive ideas, and that stops scaling very quickly. We need something that involves a bit less thinking on our part.

Enter the Interactive Connectivity Establishment (ICE) protocol. Like STUN and TURN, ICE has its roots in the telephony world, and so the RFC is full of SIP and SDP and signalling sessions and dialing and so forth. However, if you push past that, it also specifies a stunningly elegant algorithm for figuring out the best way to get a connection.

Ready? The algorithm is: try everything at once, and pick the best thing that works. That’s it. Isn’t that amazing?

Let’s look at this algorithm in a bit more detail. We’re going to deviate from the ICE spec here and there, so if you’re trying to implement an interoperable ICE client, you should go read <a href="https://tools.ietf.org/html/rfc8445" target="_blank" rel="noreferer noopener">RFC 8445</a> and implement that. We’ll skip all the telephony-oriented stuff to focus on the core logic, and suggest a few places where you have more degrees of freedom than the ICE spec suggests.

To communicate with a peer, we start by gathering a list of candidate endpoints for our local socket. A candidate is any `ip:port` that our peer might, perhaps, be able to use in order to speak to us. We don’t need to be picky at this stage, the list should include at least:

- IPv6 `ip:ports`

- IPv4 LAN `ip:ports`

- IPv4 WAN `ip:ports` discovered by STUN (possibly via a NAT64 translator)

- IPv4 WAN `ip:port` allocated by a port mapping protocol

- Operator-provided endpoints (e.g. for statically configured port forwards)

Then, we swap candidate lists with our peer through the side channel, and start sending probe packets at each others’ endpoints. Again, at this point you don’t discriminate: if the peer provided you with 15 endpoints, you send “are you there?” probes to all 15 of them.

These packets are pulling double duty. Their first function is to act as the packets that open up the firewalls and pierce the NATs, like we’ve been doing for this entire article. But the other is to act as a health check. We’re exchanging (hopefully authenticated) “ping” and “pong” packets, to check if a particular path works end to end.

Finally, after some time has passed, we pick the “best” (according to some heuristic) candidate path that was observed to work, and we’re done.

The beauty of this algorithm is that if your heuristic is right, you’ll always get an optimal answer. ICE has you score your candidates ahead of time (usually: LAN \> WAN \> WAN+NAT), but it doesn’t have to be that way. Starting with v0.100.0, Tailscale switched from a hardcoded preference order to round-trip latency, which tends to result in the same LAN \> WAN \> WAN+NAT ordering. But unlike static ordering, we discover which “category” a path falls into organically, rather than having to guess ahead of time.

The ICE spec structures the protocol as a “probe phase” followed by an “okay let’s communicate” phase, but there’s no reason you *need* to strictly order them. In Tailscale, we upgrade connections on the fly as we discover better paths, and all connections start out with DERP preselected. That means you can use the connection immediately through the fallback path, while path discovery runs in parallel. Usually, after a few seconds, we’ll have found a better path, and your connection transparently upgrades to it.

One thing to be wary of is asymmetric paths. ICE goes to some effort to ensure that both peers have picked the same network path, so that there’s definite bidirectional packet flow to keep all the NATs and firewalls open. You don’t have to go to the same effort, but you *do* have to ensure that there’s bidirectional traffic along all paths you’re using. That can be as simple as continuing to send ping/pong probes periodically.

To be really robust, you also need to detect that your currently selected path has failed (say, because maintenance caused your NAT’s state to get dumped on the floor), and downgrade to another path. You can do this by continuing to probe all possible paths and keep a set of “warm” fallbacks ready to go, but downgrades are rare enough that it’s probably more efficient to fall all the way back to your relay of last resort, then restart path discovery.

Finally, we should mention security. Throughout this article, I’ve assumed that the “upper layer” protocol you’ll be running over this connection brings its own security (QUIC has TLS certs, WireGuard has its own public keys…). If that’s not the case, you absolutely need to bring your own. Once you’re dynamically switching paths at runtime, IP-based security becomes meaningless (not that it was worth much in the first place), and you *must* have at least end-to-end authentication.

If you have security for your upper layer, strictly speaking it’s okay if your ping/pong probes are spoofable. The worst that can happen is that an attacker can persuade you to relay your traffic through them. In the presence of e2e security, that’s not a *huge* deal (although obviously it depends on your threat model). But for good measure, you might as well authenticate and encrypt the path discovery packets as well. Consult your local application security engineer for how to do that safely.

### Concluding our connectivity chat

At last, we’re done. If you implement all of the above, you’ll have state of the art NAT traversal software that can get direct connections established in the widest possible array of situations. And you’ll have your relay network to pick up the slack when traversal fails, as it likely will for a long tail of cases.

This is all quite complicated! It’s one of those problems that’s fun to explore, but quite fiddly to get right, especially if you start chasing the long tail of opportunities for just that little bit more connectivity.

The good news is that, once you’ve done it, you have something of a superpower: you get to explore the exciting and relatively under-explored world of peer-to-peer applications. So many interesting ideas for decentralized software fall at the first hurdle, when it turns out that talking to each other on the internet is harder than expected. But now you know how to get past that, so go build cool stuff!

**Here’s a parting “TL;DR” recap:** For robust NAT traversal, you need the following ingredients:

- A UDP-based protocol to augment

- Direct access to a socket in your program

- A communication side channel with your peers

- A couple of STUN servers

- A network of fallback relays (optional, but highly recommended)

Then, you need to:

- Enumerate all the `ip:ports` for your socket on your directly connected interfaces

- Query STUN servers to discover WAN `ip:ports` and the “difficulty” of your NAT, if any

- Try using the port mapping protocols to find more WAN `ip:ports`

- Check for NAT64 and discover a WAN `ip:port` through that as well, if applicable

- Exchange all those `ip:ports` with your peer through your side channel, along with some cryptographic keys to secure everything.

- Begin communicating with your peer through fallback relays (optional, for quick connection establishment)

- Probe all of your peer’s `ip:ports` for connectivity and if necessary/desired, also execute birthday attacks to get through harder NATs

- As you discover connectivity paths that are better than the one you’re currently using, transparently upgrade away from the previous paths.

- If the active path stops working, downgrade as needed to maintain connectivity.

- Make sure everything is encrypted and authenticated end-to-end.

</div>

</div>

<div class="caption-new flex items-center gap-2 font-normal text-gray-500 md:px-8 lg:hidden">

Share

<div class="flex rounded-full bg-gray-700 fill-white p-1 transition duration-300 hover:bg-gray-300 hover:fill-black">

</div>

<div class="flex rounded-full bg-gray-700 fill-white transition duration-300 hover:bg-gray-300 hover:fill-black">

</div>

<div class="flex rounded-full bg-gray-700 fill-white transition duration-300 hover:bg-gray-300 hover:fill-black">

</div>

</div>

<div class="my-16 flex w-full justify-center">

</div>

</div>

<div class="mt-14 hidden h-fit w-full flex-col gap-6 lg:flex">

<div class="flex flex-col items-start gap-2 border-t-[1px] border-gray-300 px-2 pt-2">

Author

<div class="flex items-center gap-1 text-sm font-normal leading-[0.875rem] tracking-[-0.018rem]">

<img src="https://cdn.sanity.io/images/w77i7m8x/production/c1d565287da262060d5300fef5cbce3953d78617-1200x1197.jpg?w=3840&amp;q=75&amp;fit=clip&amp;auto=format" class="h-8 w-8 text-xs border-white rounded-full border-[1.5px] object-cover" style="color:transparent;background-size:cover;background-position:50% 50%;background-repeat:no-repeat;background-image:url(&quot;data:image/svg+xml;charset=utf-8,%3Csvg xmlns=&#39;http://www.w3.org/2000/svg&#39; viewBox=&#39;0 0 1200 1197&#39;%3E%3Cfilter id=&#39;b&#39; color-interpolation-filters=&#39;sRGB&#39;%3E%3CfeGaussianBlur stdDeviation=&#39;20&#39;/%3E%3CfeColorMatrix values=&#39;1 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0 0 0 100 -1&#39; result=&#39;s&#39;/%3E%3CfeFlood x=&#39;0&#39; y=&#39;0&#39; width=&#39;100%25&#39; height=&#39;100%25&#39;/%3E%3CfeComposite operator=&#39;out&#39; in=&#39;s&#39;/%3E%3CfeComposite in2=&#39;SourceGraphic&#39;/%3E%3CfeGaussianBlur stdDeviation=&#39;20&#39;/%3E%3C/filter%3E%3Cimage width=&#39;100%25&#39; height=&#39;100%25&#39; x=&#39;0&#39; y=&#39;0&#39; preserveAspectRatio=&#39;none&#39; style=&#39;filter: url(%23b);&#39; href=&#39;data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/wcAAwAB/ucNC4UAAAAASUVORK5CYII=&#39;/%3E%3C/svg%3E&quot;)" loading="lazy" decoding="async" data-nimg="1" srcset="https://cdn.sanity.io/images/w77i7m8x/production/c1d565287da262060d5300fef5cbce3953d78617-1200x1197.jpg?w=1200&amp;q=75&amp;fit=clip&amp;auto=format 1x, https://cdn.sanity.io/images/w77i7m8x/production/c1d565287da262060d5300fef5cbce3953d78617-1200x1197.jpg?w=3840&amp;q=75&amp;fit=clip&amp;auto=format 2x" width="1200" height="1197" alt="David Anderson" />David Anderson

</div>

</div>

<div class="caption-new flex items-center gap-2 px-2 font-normal text-gray-500">

Share

<div class="flex rounded-full bg-gray-700 fill-white p-1 transition duration-300 hover:bg-gray-300 hover:fill-black">

</div>

<div class="flex rounded-full bg-gray-700 fill-white transition duration-300 hover:bg-gray-300 hover:fill-black">

</div>

<div class="flex rounded-full bg-gray-700 fill-white transition duration-300 hover:bg-gray-300 hover:fill-black">

</div>

</div>

</div>

</div>

<div class="container">

Loading...

</div>

</div>
