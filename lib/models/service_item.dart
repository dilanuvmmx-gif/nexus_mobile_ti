import 'package:flutter/material.dart';

class ServiceItem {
  final String id;
  final String title;
  final String category;
  final String shortDescription;
  final String sla;
  final double basePrice;
  final List<String> includes;
  final List<String> requirements;
  final IconData icon;

  const ServiceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.shortDescription,
    required this.sla,
    required this.basePrice,
    required this.includes,
    required this.requirements,
    required this.icon,
  });
}

const List<String> serviceCategories = [
  'Todos',
  'Soporte',
  'Redes',
  'Servidores',
  'Ciberseguridad',
];

const List<ServiceItem> catalogServices = [
  ServiceItem(
    id: 'srv-01',
    title: 'Mantenimiento Preventivo y Correctivo',
    category: 'Soporte',
    shortDescription:
        'Diagnóstico de hardware, limpieza interna, actualización de SO y recuperación básica de datos.',
    sla: 'Respuesta máxima en 4 horas hábiles',
    basePrice: 1200,
    includes: [
      'Revisión física y térmica de equipos',
      'Optimización de sistema operativo y drivers',
      'Respaldo preventivo en unidad designada',
    ],
    requirements: [
      'Acceso físico al equipo en horario laboral',
      'Credenciales temporales de administrador',
    ],
    icon: Icons.build_circle_outlined,
  ),
  ServiceItem(
    id: 'srv-02',
    title: 'Certificación de Cableado Cat 6A',
    category: 'Redes',
    shortDescription:
        'Diseño, instalación y certificación de nodos de red y Wi-Fi empresarial.',
    sla: 'Respuesta máxima en 8 horas hábiles',
    basePrice: 3500,
    includes: [
      'Pruebas de continuidad y atenuación por nodo',
      'Etiquetado estructurado en patch panel',
      'Reporte técnico PDF con resultados',
    ],
    requirements: [
      'Plano básico de oficinas o ubicación de racks',
      'Ventana de mantenimiento acordada',
    ],
    icon: Icons.settings_ethernet,
  ),
  ServiceItem(
    id: 'srv-03',
    title: 'Virtualización y Migración a la Nube',
    category: 'Servidores',
    shortDescription:
        'Montaje de racks, virtualización de servidores locales y respaldos en cloud.',
    sla: 'Respuesta máxima en 2 horas críticas',
    basePrice: 6800,
    includes: [
      'Auditoría de capacidad y almacenamiento',
      'Configuración de máquinas virtuales y VLAN',
      'Política automatizada de respaldos diarios',
    ],
    requirements: [
      'Inventario de servidores actuales',
      'Acceso al centro de datos o consola cloud',
    ],
    icon: Icons.dns_outlined,
  ),
  ServiceItem(
    id: 'srv-04',
    title: 'Auditoría de Seguridad y Firewall',
    category: 'Ciberseguridad',
    shortDescription:
        'Evaluación básica de vulnerabilidades, reglas de firewall y licenciamiento.',
    sla: 'Respuesta máxima en 4 horas hábiles',
    basePrice: 4900,
    includes: [
      'Escaneo de puertos y servicios expuestos',
      'Configuración de reglas de acceso y VPN',
      'Plan de remediación priorizado',
    ],
    requirements: [
      'Autorización escrita del responsable de TI',
      'Lista de rangos IP y sucursales',
    ],
    icon: Icons.security_outlined,
  ),
];
