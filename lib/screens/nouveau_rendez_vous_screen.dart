import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/centre_sante.dart';
import '../models/rendez_vous.dart';
import '../providers/centre_provider.dart';
import '../providers/rendez_vous_provider.dart';

/// Écran de création d'un rendez-vous, avec sélection du centre de santé,
/// de la date/heure et saisie du motif.
class NouveauRendezVousScreen extends StatefulWidget {
  const NouveauRendezVousScreen({super.key});

  @override
  State<NouveauRendezVousScreen> createState() => _NouveauRendezVousScreenState();
}

class _NouveauRendezVousScreenState extends State<NouveauRendezVousScreen> {
  final _formKey = GlobalKey<FormState>();
  final _motifController = TextEditingController();
  CentreSante? _centreSelectionne;
  DateTime? _dateSelectionnee;
  TimeOfDay? _heureSelectionnee;
  bool _enEnvoi = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CentreProvider>().charger();
    });
  }

  @override
  void dispose() {
    _motifController.dispose();
    super.dispose();
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _dateSelectionnee = date);
  }

  Future<void> _choisirHeure() async {
    final heure = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
    if (heure != null) setState(() => _heureSelectionnee = heure);
  }

  Future<void> _valider() async {
    if (!_formKey.currentState!.validate()) return;
    if (_centreSelectionne == null || _dateSelectionnee == null || _heureSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Merci de compléter tous les champs.')),
      );
      return;
    }

    setState(() => _enEnvoi = true);
    final dateHeure = DateTime(
      _dateSelectionnee!.year,
      _dateSelectionnee!.month,
      _dateSelectionnee!.day,
      _heureSelectionnee!.hour,
      _heureSelectionnee!.minute,
    );

    await context.read<RendezVousProvider>().ajouter(RendezVous(
          centreSanteId: _centreSelectionne!.id!,
          centreNom: _centreSelectionne!.nom,
          date: dateHeure,
          motif: _motifController.text.trim(),
        ));

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final centres = context.watch<CentreProvider>().centres;

    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau rendez-vous')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<CentreSante>(
              initialValue: _centreSelectionne,
              decoration: const InputDecoration(labelText: 'Centre de santé', border: OutlineInputBorder()),
              items: centres
                  .map((c) => DropdownMenuItem(value: c, child: Text(c.nom)))
                  .toList(),
              onChanged: (valeur) => setState(() => _centreSelectionne = valeur),
              validator: (valeur) => valeur == null ? 'Choisissez un centre' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _motifController,
              decoration: const InputDecoration(labelText: 'Motif de consultation', border: OutlineInputBorder()),
              validator: (valeur) =>
                  (valeur == null || valeur.trim().isEmpty) ? 'Indiquez un motif' : null,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_dateSelectionnee == null
                  ? 'Choisir une date'
                  : '${_dateSelectionnee!.day}/${_dateSelectionnee!.month}/${_dateSelectionnee!.year}'),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _choisirDate,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_heureSelectionnee == null
                  ? 'Choisir une heure'
                  : _heureSelectionnee!.format(context)),
              trailing: const Icon(Icons.access_time_outlined),
              onTap: _choisirHeure,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _enEnvoi ? null : _valider,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: _enEnvoi
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Confirmer le rendez-vous'),
            ),
          ],
        ),
      ),
    );
  }
}
